<!-- What the package gives you, from one file, and what it weighs. -->
<script setup lang="ts">
const does = [
  { h: "git feat, git fix…", t: "One command per type, with the ticket from the branch." },
  { h: "A commit-msg hook", t: "Rejects a wrong message. Installs by itself, or plugs into your Husky." },
  { h: "A check for pull requests", t: "One line in CI, for every commit and the title." },
  { h: "One list of types", t: "Each with its release level, for your release tool to read." },
];
</script>

<template>
  <section class="all" aria-labelledby="all-title">
    <h2 id="all-title">All of this in one small package</h2>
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
      <p class="stat">
        <strong>0</strong> dependencies · <strong>18.1 kB</strong> packed
        <span class="sub">55.5 kB unpacked, 16 files (npm pack)</span>
      </p>
      <p class="links">
        <a href="./installation">Get started</a>
        <a href="./drop">What you can drop</a>
      </p>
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
.main {
  max-width: 640px;
  margin: 0 auto;
  border: 1.5px solid var(--sg-teal);
  border-radius: 10px;
  padding: 24px 28px 22px;
  background: var(--sg-term-bg);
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
.sub {
  display: block;
  font-size: 12px;
  color: var(--vp-c-text-3);
}
@media (max-width: 759px) {
  .main {
    padding: 20px;
  }
}
</style>
