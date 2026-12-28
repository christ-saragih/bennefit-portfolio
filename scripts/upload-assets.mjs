// Upload local files in public/assets/** to Supabase Storage following the path
// convention used by supabase/seed.sql. Idempotent (upsert), re-runnable.
//
// Run:
//   node --env-file=.env.local scripts/upload-assets.mjs
//   (or: npm run upload-assets)
//
// Requires in .env.local:
//   VITE_SUPABASE_URL=...
//   SUPABASE_SERVICE_ROLE_KEY=...   ← Supabase → Settings → API → service_role
//
// ⚠️  The service_role key bypasses RLS. NEVER prefix it with VITE_ (that would
//     ship it to the browser) and NEVER commit it. .env.local is gitignored.

import { createClient } from "@supabase/supabase-js";
import { readdir, readFile } from "node:fs/promises";
import { join, extname } from "node:path";
import { fileURLToPath } from "node:url";

// Sanitize: strip whitespace/CR and any trailing slashes from the URL — a stray
// trailing "/" turns the endpoint into "...co//storage/v1/..." which Storage
// rejects with "Invalid path specified in request URL".
const url = (process.env.VITE_SUPABASE_URL ?? "")
  .trim()
  .replace(/\/(rest|auth|storage|graphql)\/v1\/?$/, "") // strip pasted endpoint path
  .replace(/\/+$/, "");
const serviceKey = (process.env.SUPABASE_SERVICE_ROLE_KEY ?? "").trim();

if (!url || !serviceKey) {
  console.error(
    "Missing env vars.\n" +
      "  Run: node --env-file=.env.local scripts/upload-assets.mjs\n" +
      "  And ensure .env.local has VITE_SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY."
  );
  process.exit(1);
}

// Diagnostics — JSON.stringify reveals hidden characters (e.g. "\r", spaces).
console.log("Supabase URL    :", JSON.stringify(url));
console.log("Service key len :", serviceKey.length, "(JWT usually > 200 chars)");
try {
  // eslint-disable-next-line no-new
  new URL(url);
} catch {
  console.error(
    `\n✗ VITE_SUPABASE_URL is not a valid URL: ${JSON.stringify(url)}\n` +
      "  It should look like https://<project-ref>.supabase.co (no trailing slash, no path)."
  );
  process.exit(1);
}

const supabase = createClient(url, serviceKey, {
  auth: { persistSession: false },
});

const ASSETS = fileURLToPath(new URL("../public/assets", import.meta.url));

const CONTENT_TYPES = {
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".webp": "image/webp",
  ".gif": "image/gif",
  ".svg": "image/svg+xml",
  ".pdf": "application/pdf",
};

let uploaded = 0;
let failed = 0;
let dumpedFirstError = false;

async function upload(localPath, bucket, destPath) {
  try {
    const buffer = await readFile(localPath);
    const contentType =
      CONTENT_TYPES[extname(localPath).toLowerCase()] ||
      "application/octet-stream";
    // Blob is the most broadly supported body type for storage-js in Node.
    const body = new Blob([buffer], { type: contentType });
    const { error } = await supabase.storage
      .from(bucket)
      .upload(destPath, body, { contentType, upsert: true });
    if (error) throw error;
    console.log(`  ✓ ${bucket}/${destPath}`);
    uploaded++;
  } catch (e) {
    console.error(`  ✗ ${bucket}/${destPath} — ${e.message}`);
    if (!dumpedFirstError) {
      dumpedFirstError = true;
      console.error(
        "\n  ↳ First error detail:\n" +
          JSON.stringify(e, Object.getOwnPropertyNames(e), 2) +
          "\n"
      );
    }
    failed++;
  }
}

async function entries(dir) {
  try {
    return await readdir(dir, { withFileTypes: true });
  } catch {
    return [];
  }
}

async function main() {
  // Connectivity + bucket check (validates URL + key without touching files).
  const { data: buckets, error: bucketErr } =
    await supabase.storage.listBuckets();
  if (bucketErr) {
    console.error(
      `\n✗ Cannot reach Storage / list buckets: ${bucketErr.message}\n` +
        "  → Usually a wrong VITE_SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY.\n"
    );
    process.exitCode = 1;
    return;
  }
  const names = buckets.map((b) => b.name);
  console.log("Buckets found   :", names.join(", ") || "(none)");
  const required = ["avatars", "projects", "logos", "documents"];
  const missing = required.filter((b) => !names.includes(b));
  if (missing.length) {
    console.error(
      `\n✗ Missing bucket(s): ${missing.join(", ")}\n` +
        "  → Re-run the Storage section of supabase/schema.sql (the\n" +
        "    `insert into storage.buckets ...` statement), or create them in the\n" +
        "    Dashboard → Storage, then run this again.\n"
    );
    process.exitCode = 1;
    return;
  }
  console.log("");

  const imagesDir = join(ASSETS, "images");
  const cvDir = join(ASSETS, "cv");
  const imageEntries = await entries(imagesDir);

  // avatars ← images/profile.*
  for (const e of imageEntries) {
    if (e.isFile() && /^profile\./i.test(e.name)) {
      await upload(join(imagesDir, e.name), "avatars", e.name);
    }
  }

  // documents ← cv/*
  for (const e of await entries(cvDir)) {
    if (e.isFile()) await upload(join(cvDir, e.name), "documents", e.name);
  }

  // logos     ← images/companies/*
  // documents ← images/certificates/*   (matches certifications.image_path)
  // projects  ← images/<slug>/*
  for (const dir of imageEntries) {
    if (!dir.isDirectory()) continue;
    const subDir = join(imagesDir, dir.name);
    for (const f of await entries(subDir)) {
      if (!f.isFile()) continue;
      if (dir.name === "companies") {
        await upload(join(subDir, f.name), "logos", `companies/${f.name}`);
      } else if (dir.name === "certificates") {
        await upload(join(subDir, f.name), "documents", `certificates/${f.name}`);
      } else {
        await upload(join(subDir, f.name), "projects", `${dir.name}/${f.name}`);
      }
    }
  }

  console.log(`\nDone — ${uploaded} uploaded, ${failed} failed.`);
  process.exitCode = failed > 0 ? 1 : 0;
}

main();
