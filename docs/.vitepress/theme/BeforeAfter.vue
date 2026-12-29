<!-- The usual stack next to semantic-git: what you install, and what it weighs. -->
<template>
  <div class="ba">
    <section class="card">
      <h3>The usual stack</h3>
      <ul>
        <li>husky</li>
        <li>commitlint</li>
        <li>config-conventional</li>
        <li>a title Action</li>
        <li>4 lists of types</li>
      </ul>
      <p class="stat"><strong>72</strong> packages · <strong>28 MB</strong></p>
    </section>
    <section class="card win">
      <h3>semantic-git</h3>
      <ul>
        <li class="one">.semantic-git.json</li>
      </ul>
      <p class="stat"><strong>0</strong> dependencies · <strong>18 kB</strong></p>
    </section>
    <p class="note">
      Husky, @commitlint/cli and config-conventional in a new project, measured with npm 11.
    </p>
  </div>
</template>

<style scoped>
.ba {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
  margin: 24px 0;
}
.card {
  border: 1px solid var(--sg-term-line);
  border-radius: 8px;
  padding: 18px 20px;
  background: var(--sg-term-bg);
}
.card.win {
  border-color: var(--sg-teal);
}
h3 {
  margin: 0 0 12px;
  border: 0;
  padding: 0;
  font-size: 15px;
  letter-spacing: 0;
  color: var(--vp-c-text-2);
}
.win h3 {
  color: var(--sg-teal);
}
ul {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}
li {
  margin: 0;
  padding: 2px 10px;
  border: 1px solid var(--sg-term-line);
  border-radius: 999px;
  font-family: var(--vp-font-family-mono);
  font-size: 13px;
  color: var(--vp-c-text-1);
}
li.one {
  border-color: var(--sg-teal);
  color: var(--sg-teal);
  font-weight: 700;
}
.stat {
  margin: 18px 0 0;
  color: var(--vp-c-text-2);
}
.stat strong {
  font-size: 28px;
  color: var(--vp-c-text-1);
}
.win .stat strong {
  color: var(--sg-teal);
}
.note {
  grid-column: 1 / -1;
  margin: 0;
  font-size: 13px;
  color: var(--vp-c-text-3);
}
@media (max-width: 639px) {
  .ba {
    grid-template-columns: 1fr;
  }
}
</style>
