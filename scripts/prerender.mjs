// Second half of `npm run build`: writes the real content of every page into dist/
// so search engines and link previews don't have to run JavaScript to see it.
//
//   index.html, projects.html, projects/<slug>.html   one file per page
//   404.html                                          served by Vercel with status 404
//   app-shell.html                                    empty app, for projects published
//                                                     in Supabase after this build
//   sitemap.xml
//
// Content is read from Supabase with the public anon key. After adding a project
// or changing text, redeploy so the HTML and the sitemap include it; visitors get
// the current content either way.

import { createServer, loadEnv } from "vite";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));
const dist = join(root, "dist");
const SEO_BLOCK = /<!--seo-->[\s\S]*?<!--\/seo-->/;
const ROOT_DIV = '<div id="root"></div>';

async function main() {
  const env = loadEnv("production", root, "VITE_");
  if (!env.VITE_SUPABASE_URL || !env.VITE_SUPABASE_ANON_KEY) {
    // Preview deployments may not have the variables; production must.
    const message = "VITE_SUPABASE_URL / VITE_SUPABASE_ANON_KEY are not set";
    if (process.env.VERCEL_ENV === "production") throw new Error(message);
    console.warn(`prerender: skipped, ${message}`);
    return;
  }

  const template = await readFile(join(dist, "index.html"), "utf8");
  if (!SEO_BLOCK.test(template) || !template.includes(ROOT_DIV)) {
    throw new Error("dist/index.html has no <!--seo--> block or empty root div; run `vite build` first");
  }
  // Function replacements: content may contain "$&", which a plain string would expand.
  const page = (head, body) =>
    template.replace(SEO_BLOCK, () => head).replace(ROOT_DIV, () => body);
  const write = async (file, content) => {
    await mkdir(dirname(join(dist, file)), { recursive: true });
    await writeFile(join(dist, file), content);
  };

  const vite = await createServer({
    root,
    mode: "production",
    appType: "custom",
    logLevel: "error",
    server: { middlewareMode: true, hmr: false, watch: null },
    optimizeDeps: { noDiscovery: true },
  });
  try {
    const { renderSite, shellHead } = await vite.ssrLoadModule("/entry-server.tsx");
    const { pages, sitemap } = await renderSite();
    await write("app-shell.html", page(shellHead(), ROOT_DIV));
    for (const p of pages) await write(p.file, page(p.head, p.body));
    await write("sitemap.xml", sitemap);
    console.log(`prerender: ${pages.length} pages + sitemap.xml`);
  } finally {
    await vite.close();
  }
}

main()
  .catch((e) => {
    console.error("prerender failed:", e);
    process.exitCode = 1;
  })
  // supabase-js may keep timers alive.
  .finally(() => process.exit());
