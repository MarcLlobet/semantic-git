import { defineConfig } from "vitepress";
import { withMermaid } from "vitepress-plugin-mermaid";

// DOCS_BASE and DOCS_VERSION come from scripts/build-docs.sh: a pull request's
// preview lives at /semantic-git/PR-<number>/, the release at /semantic-git/.
const base = process.env.DOCS_BASE ?? "/semantic-git/";
const version = process.env.DOCS_VERSION ?? "dev";
const repo = "https://github.com/MarcLlobet/semantic-git";

export default withMermaid(
  defineConfig({
    base,
    lang: "en",
    title: "semantic-git",
    description:
      "Commit types you choose, as git commands, checked the same way on your machine and in CI.",
    cleanUrls: true,
    lastUpdated: false,
    head: [["link", { rel: "icon", href: `${base}favicon.svg` }]],
    themeConfig: {
      logo: "/favicon.svg",
      nav: [
        { text: "Examples", link: "/examples" },
        { text: "Docs", link: "/installation" },
        {
          text: `v${version}`,
          items: [
            { text: "Changelog", link: `${repo}/releases` },
            { text: "npm", link: "https://www.npmjs.com/package/semantic-git" },
          ],
        },
      ],
      sidebar: [
        {
          text: "Start",
          items: [
            { text: "Examples", link: "/examples" },
            { text: "Installation", link: "/installation" },
            { text: "Starter configuration", link: "/starter" },
          ],
        },
        {
          text: "Use it",
          items: [
            { text: "Commands", link: "/usage" },
            { text: "Local and CI in sync", link: "/team" },
          ],
        },
        {
          text: "Reference",
          items: [
            { text: "Configuration", link: "/configuration" },
            { text: "Troubleshooting", link: "/troubleshooting" },
          ],
        },
      ],
      socialLinks: [{ icon: "github", link: repo }],
      search: { provider: "local" },
      editLink: {
        pattern: `${repo}/edit/main/docs/:path`,
        text: "Edit this page",
      },
      outline: { level: [2, 3] },
      footer: {
        message: "MIT licensed. Plain bash and git, zero dependencies.",
      },
    },
    markdown: {
      theme: { light: "github-light", dark: "github-dark" },
    },
    // A system font: Mermaid measures the labels before the web fonts load.
    mermaid: {
      theme: "neutral",
      fontFamily: "system-ui, -apple-system, Segoe UI, sans-serif",
      flowchart: { padding: 14 },
    },
  }),
);
