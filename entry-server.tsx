import { StrictMode } from "react";
import { renderToString } from "react-dom/server";
import { StaticRouter } from "react-router-dom/server";
import { dehydrate } from "@tanstack/react-query";
import App from "./App";
import { createQueryClient } from "./lib/queryClient";
import { supabase } from "./lib/supabase";
import * as api from "./lib/queries";
import {
  HOME_META,
  NOT_FOUND_META,
  PROJECTS_META,
  SITE_URL,
  headTags,
  homeJsonLd,
  projectJsonLd,
  projectMeta,
  scriptJson,
} from "./lib/seo";

// Loaded by scripts/prerender.mjs at build time only; never shipped to the browser.

export interface RenderedPage {
  /** File in dist/. Vercel's cleanUrls serves "projects/x.html" as /projects/x. */
  file: string;
  head: string;
  body: string;
}

function renderPage(
  file: string,
  path: string,
  head: string,
  data: [key: string[], value: unknown][]
): RenderedPage {
  const queryClient = createQueryClient();
  for (const [key, value] of data) queryClient.setQueryData(key, value);
  const html = renderToString(
    <StrictMode>
      <StaticRouter location={path}>
        <App queryClient={queryClient} />
      </StaticRouter>
    </StrictMode>
  );
  // A loader or an error in the output means a query the page needs is missing here.
  if (/role="(status|alert)"/.test(html)) {
    throw new Error(`${path} was rendered without all of its data`);
  }
  return {
    file,
    head,
    body:
      `<div id="root">${html}</div>\n    ` +
      `<script type="application/json" id="app-state">${scriptJson(dehydrate(queryClient))}</script>`,
  };
}

/** Head for the page that serves projects published after the last build. */
export const shellHead = () =>
  headTags({ title: HOME_META.title, description: HOME_META.description });

export async function renderSite(): Promise<{ pages: RenderedPage[]; sitemap: string }> {
  const [profile, socials, experiences, education, certifications, skills, projects, dates] =
    await Promise.all([
      api.getProfile(),
      api.getSocialLinks(),
      api.getExperiences(),
      api.getEducation(),
      api.getCertifications(),
      api.getSkills(),
      api.getProjects(),
      supabase.from("projects").select("slug, updated_at").eq("is_published", true),
    ]);
  if (dates.error) throw dates.error;

  // Navbar and footer data, needed on every page.
  const common: [string[], unknown][] = [
    [["profile"], profile],
    [["social_links"], socials],
  ];

  const pages = [
    renderPage(
      "index.html",
      "/",
      headTags(HOME_META, homeJsonLd({ profile, socials, experiences, education, skills })),
      [
        ...common,
        [["experiences"], experiences],
        [["education"], education],
        [["certifications"], certifications],
        [["skills"], skills],
        [["projects"], projects],
      ]
    ),
    renderPage("projects.html", "/projects", headTags(PROJECTS_META), [
      ...common,
      [["projects"], projects],
    ]),
    renderPage("404.html", "/404", headTags(NOT_FOUND_META), common),
    ...projects.map((p) =>
      renderPage(
        `projects/${p.id}.html`,
        `/projects/${p.id}`,
        headTags(projectMeta(p), projectJsonLd(p)),
        [...common, [["project", p.id], p]]
      )
    ),
  ];

  const lastmod = new Map(dates.data.map((d) => [d.slug, d.updated_at.slice(0, 10)]));
  const newest = [...lastmod.values()].sort().at(-1);
  const urls = [
    ["/", newest],
    ["/projects", newest],
    ...projects.map((p) => [`/projects/${p.id}`, lastmod.get(p.id)]),
  ];
  const sitemap = [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
    ...urls.map(
      ([path, date]) =>
        `  <url><loc>${SITE_URL}${path}</loc>${date ? `<lastmod>${date}</lastmod>` : ""}</url>`
    ),
    "</urlset>",
    "",
  ].join("\n");

  return { pages, sitemap };
}
