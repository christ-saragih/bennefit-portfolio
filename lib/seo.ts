import type { Education, Experience, Profile, Project, SkillCategory, SocialLink } from "../types";

// Everything search engines read about a page. Used twice: at build time by
// entry-server.tsx (written into the HTML) and in the browser by useSeo().

export const SITE_URL = "https://bennefit-portfolio.vercel.app";
export const SITE_NAME = "Bennefit Christy Saragih";
const OG_IMAGE = `${SITE_URL}/assets/og-image.png`;

export interface PageMeta {
  title: string;
  description: string;
  /** Path of the page, e.g. "/projects". Left out when there is no canonical URL. */
  path?: string;
  noindex?: boolean;
}

/** Search results cut descriptions at roughly 160 characters, so end on a whole word. */
function clip(text: string, max = 160): string {
  const clean = text.replace(/\s+/g, " ").trim();
  if (clean.length <= max) return clean;
  return `${clean.slice(0, max - 1).replace(/[\s,.;:—–-]+\S*$/, "")}…`;
}

export const HOME_META: PageMeta = {
  title: `${SITE_NAME} | Full-Stack Developer & Data Engineer`,
  description:
    "Portfolio of Bennefit Christy Saragih, Full-Stack Developer & Data Engineer in Jakarta, Indonesia. Web apps, dashboards, and data pipelines. Open to freelance.",
  path: "/",
};

export const PROJECTS_META: PageMeta = {
  title: `Projects | ${SITE_NAME}`,
  description:
    "Web apps, internal platforms, and data systems built by Bennefit Christy Saragih at work, during internships, and as personal projects.",
  path: "/projects",
};

export const NOT_FOUND_META: PageMeta = {
  title: `Page Not Found | ${SITE_NAME}`,
  description: "This page doesn't exist or was moved.",
  noindex: true,
};

export function projectMeta(project: Project): PageMeta {
  return {
    title: `${project.name} | ${SITE_NAME}`,
    description: clip(
      project.summary ??
        `${project.name}, a project by ${SITE_NAME}. ${project.description.join(" ")}`
    ),
    path: `/projects/${project.id}`,
  };
}

// ---------- browser ----------
function setMeta(attr: "name" | "property", key: string, content: string) {
  let el = document.head.querySelector<HTMLMetaElement>(`meta[${attr}="${key}"]`);
  if (!el) {
    el = document.createElement("meta");
    el.setAttribute(attr, key);
    document.head.append(el);
  }
  el.content = content;
}

export function applyMeta(meta: PageMeta) {
  document.title = meta.title;
  setMeta("name", "description", meta.description);
  setMeta("name", "robots", meta.noindex ? "noindex" : "index, follow");
  setMeta("property", "og:title", meta.title);
  setMeta("property", "og:description", meta.description);
  setMeta("name", "twitter:title", meta.title);
  setMeta("name", "twitter:description", meta.description);

  let canonical = document.head.querySelector<HTMLLinkElement>('link[rel="canonical"]');
  if (meta.path === undefined) {
    canonical?.remove();
    return;
  }
  if (!canonical) {
    canonical = document.createElement("link");
    canonical.rel = "canonical";
    document.head.append(canonical);
  }
  canonical.href = SITE_URL + meta.path;
  setMeta("property", "og:url", SITE_URL + meta.path);
}

// ---------- build ----------
const escapeHtml = (s: string) =>
  s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

/** JSON that is safe inside a <script> element. */
export const scriptJson = (value: unknown) => JSON.stringify(value).replace(/</g, "\\u003c");

export function headTags(meta: PageMeta, jsonLd?: object): string {
  const title = escapeHtml(meta.title);
  const description = escapeHtml(meta.description);
  const url = meta.path === undefined ? null : SITE_URL + meta.path;
  return [
    `<title>${title}</title>`,
    `<meta name="description" content="${description}" />`,
    `<meta name="robots" content="${meta.noindex ? "noindex" : "index, follow"}" />`,
    url && `<link rel="canonical" href="${url}" />`,
    `<meta property="og:type" content="website" />`,
    `<meta property="og:site_name" content="${SITE_NAME}" />`,
    url && `<meta property="og:url" content="${url}" />`,
    `<meta property="og:title" content="${title}" />`,
    `<meta property="og:description" content="${description}" />`,
    `<meta property="og:image" content="${OG_IMAGE}" />`,
    `<meta property="og:image:width" content="1200" />`,
    `<meta property="og:image:height" content="630" />`,
    `<meta property="og:image:alt" content="${escapeHtml(HOME_META.title)}" />`,
    `<meta name="twitter:card" content="summary_large_image" />`,
    `<meta name="twitter:title" content="${title}" />`,
    `<meta name="twitter:description" content="${description}" />`,
    `<meta name="twitter:image" content="${OG_IMAGE}" />`,
    jsonLd && `<script type="application/ld+json">${scriptJson(jsonLd)}</script>`,
  ]
    .filter(Boolean)
    .join("\n    ");
}

const PERSON_ID = `${SITE_URL}/#person`;

/** Tells Google which person this site is about, and which profiles are the same person. */
export function homeJsonLd(d: {
  profile: Profile;
  socials: SocialLink[];
  experiences: Experience[];
  education: Education[];
  skills: SkillCategory[];
}) {
  const employer = d.experiences.find((e) => e.period.endsWith("Present"));
  return {
    "@context": "https://schema.org",
    "@graph": [
      { "@type": "WebSite", "@id": `${SITE_URL}/#website`, url: `${SITE_URL}/`, name: SITE_NAME },
      {
        "@type": "ProfilePage",
        "@id": `${SITE_URL}/#profile`,
        url: `${SITE_URL}/`,
        name: HOME_META.title,
        isPartOf: { "@id": `${SITE_URL}/#website` },
        mainEntity: {
          "@type": "Person",
          "@id": PERSON_ID,
          name: d.profile.name,
          url: `${SITE_URL}/`,
          image: d.profile.photoUrl ?? undefined,
          jobTitle: d.profile.role,
          description: d.profile.about,
          homeLocation: { "@type": "Place", name: d.profile.location },
          worksFor: employer && { "@type": "Organization", name: employer.company },
          alumniOf: d.education.map((e) => ({
            "@type": "EducationalOrganization",
            name: e.institution,
          })),
          knowsAbout: d.skills.flatMap((s) => s.skills),
          sameAs: d.socials.map((s) => s.url).filter((u) => u.startsWith("http")),
        },
      },
    ],
  };
}

export function projectJsonLd(project: Project) {
  const meta = projectMeta(project);
  const url = SITE_URL + meta.path;
  return {
    "@context": "https://schema.org",
    "@graph": [
      {
        "@type": "CreativeWork",
        "@id": url,
        url,
        name: project.name,
        description: meta.description,
        image: project.thumbnail,
        author: { "@type": "Person", "@id": PERSON_ID, name: SITE_NAME, url: `${SITE_URL}/` },
      },
      {
        "@type": "BreadcrumbList",
        itemListElement: [
          { "@type": "ListItem", position: 1, name: "Home", item: `${SITE_URL}/` },
          { "@type": "ListItem", position: 2, name: "Projects", item: `${SITE_URL}/projects` },
          { "@type": "ListItem", position: 3, name: project.name, item: url },
        ],
      },
    ],
  };
}
