<!--
  What semantic-git replaces. The package is the main column: everything it does from
  one file. The usual stack sits beside it, smaller and muted.
-->
<script setup lang="ts">
const does = [
  { h: "git feat, git fix…", t: "One command per type, with the ticket from the branch." },
  { h: "A commit-msg hook", t: "Rejects a wrong message. Works on its own or inside Husky." },
  { h: "A check for pull requests", t: "One line in CI, for every commit and the title." },
  { h: "The release level", t: "Each type is a patch, a minor or a major." },
  { h: "Your release tool", t: "semantic-release, release-please and the rest read the same file." },
];
const stack = ["husky", "commitlint", "config-conventional", "a title Action", "4 lists of types"];
</script>

<template>
  <section class="all" aria-labelledby="all-title">
    <h2 id="all-title">All of this in one package</h2>
    <div class="ba">
      <div class="main">
        <p class="who">semantic-git <span class="file">.semantic-git.json</span></p>
        <ul class="does">
          <li v-for="d in does" :key="d.h">
            <span class="tick" aria-hidden="true">✔</span>
            <div>
              <strong>{{ d.h }}</strong>
              <span>{{ d.t }}</span>
            </div>
          </li>
        </ul>
        <p class="stat"><strong>0</strong> dependencies · <strong>18 kB</strong></p>
        <p class="links">
          <a href="./installation">Get started</a>
          <a href="./drop">What you can drop</a>
        </p>
      </div>

      <aside class="other">
        <p class="who">Instead of</p>
        <ul class="stack">
          <li v-for="s in stack" :key="s">{{ s }}</li>
        </ul>
        <p class="stat"><strong>72</strong> packages · <strong>28 MB</strong></p>
        <p class="note">
          Husky, @commitlint/cli and config-conventional in a new project, measured with npm 11.
        </p>
      </aside>
    </div>
  </section>
</template>

<style scoped>
.all {
  max-width: 1080px;
  margin: 72px auto 24px;
  padding: 0 24px;
  font-family: var(--vp-font-family-base);
}
h2 {
  margin: 0 0 24px;
  border: 0;
  padding: 0;
  text-align: center;
  font-size: 28px;
  letter-spacing: -0.02em;
}
.ba {
  display: grid;
  grid-template-columns: minmax(0, 1.7fr) minmax(0, 1fr);
  gap: 24px;
  align-items: start;
}
.main {
  border: 1.5px solid var(--sg-teal);
  border-radius: 10px;
  padding: 24px 28px 22px;
  background: var(--sg-term-bg);
}
.other {
  border: 1px solid var(--sg-term-line);
  border-radius: 10px;
  padding: 18px 20px;
  opacity: 0.8;
}
.who {
  margin: 0 0 14px;
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px 12px;
  font-size: 20px;
  font-weight: 600;
  letter-spacing: -0.01em;
  color: var(--sg-teal);
}
.other .who {
  font-size: 14px;
  font-weight: 500;
  color: var(--vp-c-text-2);
}
.file {
  font-family: var(--vp-font-family-mono);
  font-size: 13px;
  font-weight: 400;
  color: var(--vp-c-text-2);
}
.does {
  list-style: none;
  margin: 0;
  padding: 0;
  display: grid;
  gap: 12px;
}
.does li {
  margin: 0;
  display: flex;
  gap: 12px;
}
.tick {
  color: var(--sg-teal);
  font-weight: 700;
  line-height: 1.5;
}
.does strong {
  display: block;
  font-size: 16px;
  line-height: 1.4;
}
.does span:not(.tick) {
  display: block;
  font-size: 14px;
  color: var(--vp-c-text-2);
}
.stack {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}
.stack li {
  margin: 0;
  padding: 2px 10px;
  border: 1px solid var(--sg-term-line);
  border-radius: 999px;
  font-family: var(--vp-font-family-mono);
  font-size: 12px;
  color: var(--vp-c-text-2);
}
.stat {
  margin: 20px 0 0;
  color: var(--vp-c-text-2);
}
.stat strong {
  font-size: 26px;
  color: var(--vp-c-text-1);
}
.main .stat strong {
  color: var(--sg-teal);
}
.other .stat strong {
  font-size: 18px;
  font-weight: 600;
  color: var(--vp-c-text-2);
}
.links {
  margin: 14px 0 0;
  display: flex;
  gap: 18px;
  font-size: 14px;
}
.links a {
  color: var(--sg-teal);
  font-weight: 600;
  text-decoration: none;
}
.links a:hover {
  text-decoration: underline;
}
.note {
  margin: 12px 0 0;
  font-size: 12px;
  color: var(--vp-c-text-3);
}
@media (max-width: 759px) {
  .ba {
    grid-template-columns: minmax(0, 1fr);
  }
  .main {
    padding: 20px;
  }
}
</style>
