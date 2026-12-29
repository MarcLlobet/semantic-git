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
        { text: "Why", link: "/with-your-tools" },
        { text: "Guide", link: "/guide/first-commit" },
        { text: "Reference", link: "/usage" },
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
          text: "Get started",
          items: [
            { text: "What you can drop", link: "/drop" },
            { text: "With the tools you already have", link: "/with-your-tools" },
            { text: "Locally, in CI, or both", link: "/guide/local-or-ci" },
            { text: "From commit to release", link: "/why" },
            { text: "Installation", link: "/installation" },
            { text: "Starter configuration", link: "/starter" },
          ],
        },
        {
          text: "The basics",
          items: [
            { text: "1. Make your first commit", link: "/guide/first-commit" },
            { text: "2. Preview a message", link: "/guide/preview" },
            { text: "3. Choose your types", link: "/guide/types" },
            { text: "4. Add your own types", link: "/guide/own-types" },
            { text: "5. Block wrong messages", link: "/guide/stopped" },
          ],
        },
        {
          text: "Tickets",
          items: [
            { text: "6. Add the ticket from the branch", link: "/guide/tickets" },
            { text: "7. Write the message from the branch", link: "/guide/branch-message" },
            { text: "8. Require a ticket", link: "/guide/require-ticket" },
          ],
        },
        {
          text: "More",
          items: [
            { text: "9. Pass options to git commit", link: "/guide/git-options" },
            { text: "10. Skip bots", link: "/guide/bots" },
          ],
        },
        {
          text: "Your team",
          items: [
            { text: "11. Share it with your team", link: "/guide/team" },
            { text: "12. Check pull requests in CI", link: "/guide/ci" },
            { text: "13. Check commits with Husky", link: "/guide/hooks" },
          ],
        },
        {
          text: "Releases and tools",
          items: [
            { text: "14. Set the release level", link: "/guide/releases" },
            { text: "15. Use it with semantic-release", link: "/guide/semantic-release" },
            { text: "16. Use it with release-please", link: "/guide/release-please" },
            { text: "17. Use it with commit-and-tag-version", link: "/guide/commit-and-tag-version" },
            { text: "18. Use it with commitlint", link: "/guide/commitlint" },
            { text: "19. See the release in a pull request", link: "/guide/release-in-ci" },
          ],
        },
        {
          text: "Reference",
          items: [
            { text: "Commands", link: "/usage" },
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
