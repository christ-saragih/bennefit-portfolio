// Upload project screenshots to Supabase Storage AND link them to the project in
// the database (projects.thumbnail_path + project_images), in one command.
//
//   npm run sync-images                                  preview only, writes nothing
//   npm run sync-images -- --apply                       upload + update the database
//   npm run sync-images -- wedding-invitation --apply    one project only
//
// What goes where is defined in scripts/project-images.json. Files are read from
// public/assets/images/<slug>/ and stored in bucket "projects" as <slug>/<file>.
// Safe to re-run: files are overwritten, rows are updated instead of duplicated,
// and rows missing from the JSON are reported but never deleted.
//
// Needs VITE_SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in .env.local. The
// service_role key bypasses RLS: never commit it, never prefix it with VITE_.

import { createClient } from "@supabase/supabase-js";
import { readFile } from "node:fs/promises";
import { extname } from "node:path";

const CONTENT_TYPES = {
  ".png": "image/png",
  ".jpg": "image/jpeg",
  ".jpeg": "image/jpeg",
  ".webp": "image/webp",
};

const args = process.argv.slice(2);
const apply = args.includes("--apply");
const unknownFlag = args.find((a) => a.startsWith("--") && a !== "--apply");
const onlySlugs = args.filter((a) => !a.startsWith("--"));

function check(result, action) {
  if (result.error) throw new Error(`${action}: ${result.error.message}`);
  return result.data;
}

async function loadPlan() {
  const manifest = JSON.parse(
    await readFile(new URL("./project-images.json", import.meta.url), "utf8")
  );
  const slugs = onlySlugs.length ? onlySlugs : Object.keys(manifest);
  const problems = [];
  const plan = [];

  for (const slug of slugs) {
    const entry = manifest[slug];
    if (!entry) {
      problems.push(`"${slug}" is not in scripts/project-images.json`);
      continue;
    }
    const gallery = entry.gallery ?? [];
    const names = [entry.thumbnail, ...gallery.map((g) => g.file)].filter(Boolean);
    const files = [];
    for (const name of new Set(names)) {
      const contentType = CONTENT_TYPES[extname(name).toLowerCase()];
      if (!contentType) {
        problems.push(`${slug}/${name}: unsupported image type`);
        continue;
      }
      try {
        const body = await readFile(
          new URL(`../public/assets/images/${slug}/${name}`, import.meta.url)
        );
        files.push({ path: `${slug}/${name}`, body, contentType });
      } catch {
        problems.push(`public/assets/images/${slug}/${name}: file not found`);
      }
    }
    plan.push({
      slug,
      files,
      thumbnailPath: entry.thumbnail ? `${slug}/${entry.thumbnail}` : null,
      rows: gallery.map((g, i) => ({
        storage_path: `${slug}/${g.file}`,
        alt_text: g.alt ?? null,
        caption: g.caption ?? null,
        sort_order: i + 1,
      })),
    });
  }
  if (problems.length) throw new Error(problems.join("\n  "));
  return plan;
}

async function syncProject(supabase, project, item) {
  const existing = check(
    await supabase
      .from("project_images")
      .select("id, storage_path")
      .eq("project_id", project.id),
    "Read project_images"
  );
  const idByPath = new Map(existing.map((r) => [r.storage_path, r.id]));
  const wanted = new Set(item.rows.map((r) => r.storage_path));

  console.log(`\n${item.slug}`);
  for (const f of item.files) {
    console.log(`  file       ${f.path} (${Math.round(f.body.length / 1024)} KB)`);
  }
  if (item.thumbnailPath) {
    console.log(`  thumbnail  ${project.thumbnail_path ?? "(none)"} -> ${item.thumbnailPath}`);
  }
  for (const r of item.rows) {
    console.log(`  gallery ${r.sort_order}  ${idByPath.has(r.storage_path) ? "update" : "add   "} ${r.storage_path}`);
  }
  for (const r of existing) {
    if (!wanted.has(r.storage_path)) {
      console.log(`  note       ${r.storage_path} is in the database but not in the JSON; left as is`);
    }
  }
  if (!apply) return;

  // Files first: if an upload fails, the site never points at a missing image.
  for (const f of item.files) {
    check(
      await supabase.storage
        .from("projects")
        .upload(f.path, new Blob([f.body], { type: f.contentType }), {
          contentType: f.contentType,
          upsert: true,
        }),
      `Upload ${f.path}`
    );
  }
  for (const r of item.rows) {
    const id = idByPath.get(r.storage_path);
    check(
      id
        ? await supabase.from("project_images").update(r).eq("id", id)
        : await supabase.from("project_images").insert({ ...r, project_id: project.id }),
      `Save ${r.storage_path}`
    );
  }
  if (item.thumbnailPath) {
    check(
      await supabase
        .from("projects")
        .update({ thumbnail_path: item.thumbnailPath })
        .eq("id", project.id),
      "Set thumbnail"
    );
  }
  console.log("  done");
}

async function main() {
  if (unknownFlag) throw new Error(`Unknown option ${unknownFlag}`);

  // Same clean-up as upload-assets.mjs: tolerate a pasted endpoint path or slash.
  const url = (process.env.VITE_SUPABASE_URL ?? "")
    .trim()
    .replace(/\/(rest|auth|storage|graphql)\/v1\/?$/, "")
    .replace(/\/+$/, "");
  const serviceKey = (process.env.SUPABASE_SERVICE_ROLE_KEY ?? "").trim();
  if (!url || !serviceKey) {
    throw new Error("VITE_SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY must be set in .env.local");
  }

  const plan = await loadPlan();
  const supabase = createClient(url, serviceKey, { auth: { persistSession: false } });
  const projects = check(
    await supabase
      .from("projects")
      .select("id, slug, thumbnail_path")
      .in("slug", plan.map((p) => p.slug)),
    "Read projects"
  );
  const bySlug = new Map(projects.map((p) => [p.slug, p]));
  const missing = plan.filter((p) => !bySlug.has(p.slug)).map((p) => p.slug);
  if (missing.length) {
    throw new Error(
      `Not in the database yet: ${missing.join(", ")}. Run the SQL files in supabase/ first.`
    );
  }

  console.log(apply ? "Applying changes" : "PREVIEW, nothing is written. Add --apply to run it.");
  for (const item of plan) await syncProject(supabase, bySlug.get(item.slug), item);
}

main().catch((e) => {
  console.error(`\nFailed:\n  ${e.message}`);
  process.exitCode = 1;
});
