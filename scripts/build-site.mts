// Builds the GitHub Pages site for the current release into ./_site.
//   node scripts/build-site.mts            (version taken from package.json)
//   VERSION=1.2.3 node scripts/build-site.mts
// Runs directly on Node 22.18+ (native type stripping); `npm run typecheck` checks types.
import { cp, mkdir, readFile, rm, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { Marked } from "marked";
import { gfmHeadingId } from "marked-gfm-heading-id";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");
const out = join(root, "_site");
const pkg = JSON.parse(await readFile(join(root, "package.json"), "utf8")) as { version: string };
const version = (process.env.VERSION || pkg.version).replace(/^v/, "");
const repo = "https://github.com/MarcLlobet/semantic-git";

const marked = new Marked().use(gfmHeadingId());
const template = await readFile(join(root, "site", "page.html"), "utf8");

const fill = (tpl: string, values: Record<string, string>): string =>
  tpl.replace(/\{\{(\w+)\}\}/g, (_match: string, key: string) => {
    const value = values[key];
    if (value === undefined) throw new Error(`Missing template value: ${key}`);
    return value;
  });

// README/CHANGELOG are written for GitHub; make their links work on the site.
const rewriteLinks = (html: string): string =>
  html
    .replaceAll('src=".github/preview.png"', 'src="../preview.png"')
    .replaceAll('src="../.github/preview.png"', 'src="../preview.png"')
    .replaceAll("(.github/preview.png)", "(../preview.png)")
    .replaceAll('href="CHANGELOG.md"', 'href="../changelog/"')
    .replaceAll('href="CONTRIBUTING.md"', `href="${repo}/blob/v${version}/CONTRIBUTING.md"`)
    .replaceAll('href="LICENSE"', `href="${repo}/blob/v${version}/LICENSE"`);

async function page(dir: string, title: string, markdownFile: string): Promise<void> {
  const md = await readFile(join(root, markdownFile), "utf8");
  const html = fill(template, {
    title,
    version,
    root: "../",
    content: rewriteLinks(await marked.parse(md)),
  });
  await mkdir(join(out, dir), { recursive: true });
  await writeFile(join(out, dir, "index.html"), html);
}

await rm(out, { recursive: true, force: true });
await mkdir(out, { recursive: true });

await page("docs", "Documentation", "README.md");
await page("changelog", "Changelog", "CHANGELOG.md");

const landing = await readFile(join(root, "site", "index.html"), "utf8");
await writeFile(join(out, "index.html"), landing.replaceAll("{{version}}", version));
await cp(join(root, "site", "landing.css"), join(out, "landing.css"));
await cp(join(root, "site", "docs.css"), join(out, "docs.css"));
await cp(join(root, ".github", "preview.png"), join(out, "preview.png"));

console.log(`Built site for v${version} in ${out}`);
