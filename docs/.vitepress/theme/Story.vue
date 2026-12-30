<!--
  The home page's story: from a branch to a release in eight steps. The text scrolls
  on the left; the stage on the right is sticky and changes with the step in the
  middle of the screen. Everything shown is what semantic-git prints for real.
-->
<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from "vue";

type Seg = { t: string; c?: string };
type Entry = { cmd: string; out?: Seg[][] };
type Step = { title: string; text: string; term?: Entry[]; card?: "config" | "husky" | "workflow" | "pr" };

const steps: Step[] = [
  {
    title: "Start the way you always do",
    text: "A new branch, some work to do. semantic-git steps in when the commit begins. Scroll to see how.",
    term: [{ cmd: "git checkout -b ABC-123/new-feature", out: [[{ t: "Switched to a new branch 'ABC-123/new-feature'", c: "dim" }]] }],
  },
  {
    title: "Try the command",
    text: "Your commit types aren't git commands yet. Git has never heard of feat.",
    term: [{ cmd: "git feat", out: [[{ t: "git: 'feat' is not a git command.", c: "bad" }]] }],
  },
  {
    title: "Set it up with one command",
    text: "init writes the default config, feat and fix. It also installs the commit hook and turns each type into a git command.",
    card: "config",
    term: [
      { cmd: "npm i -D semantic-git", out: [[{ t: "added 1 package", c: "dim" }]] },
      {
        cmd: "npx git-semantic init",
        out: [
          [{ t: "✔ created .semantic-git.json with feat and fix", c: "ok" }],
          [{ t: '✔ added "git semantic setup" to prepare', c: "ok" }],
          [{ t: "✔ installed commit-msg hook", c: "ok" }],
          [{ t: "+ added: git feat", c: "ok" }],
          [{ t: "+ added: git fix", c: "ok" }],
        ],
      },
    ],
  },
  {
    title: "Now the command works",
    text: "git feat writes the message: the type, the ticket from the branch and the words from its name.",
    term: [
      {
        cmd: "git feat",
        out: [
          [{ t: 'git commit -m "' }, { t: "feat(ABC-123):", c: "ok" }, { t: ' new feature"' }],
          [{ t: "[ABC-123/new-feature d41dff8] feat(ABC-123): new feature", c: "dim" }],
        ],
      },
    ],
  },
  {
    title: "Local commit name checks",
    text: "A Husky commit-msg hook runs the same check on any commit, so a message typed by hand can't slip through.",
    card: "husky",
    term: [
      {
        cmd: 'git commit -m "Add new stuff"',
        out: [
          [{ t: '✖ Invalid commit message: "Add new stuff"', c: "bad" }],
          [{ t: "  expected: <type>(<scope>): <description>", c: "dim" }],
          [{ t: "  types:    feat fix", c: "dim" }],
          [{ t: "husky - commit-msg script failed (code 1)", c: "dim" }],
        ],
      },
    ],
  },
  {
    title: "Add the check to CI",
    text: "One line in a workflow checks every commit of a pull request, and its title. Nobody can skip it with --no-verify.",
    card: "workflow",
    term: [
      { cmd: "git add .github .husky && git feat", out: [[{ t: 'git commit -m "' }, { t: "feat(ABC-123):", c: "ok" }, { t: ' new feature"' }]] },
      { cmd: "git push -u origin HEAD", out: [[{ t: "branch 'ABC-123/new-feature' set up to track 'origin/…'", c: "dim" }]] },
    ],
  },
  {
    title: "Open the pull request with a careless title",
    text: "Every commit passes. The pull request title doesn't, and it becomes the commit on main. The check blocks it.",
    card: "pr",
  },
  {
    title: "Fix the title",
    text: "The check turns green, and it already knows the release this pull request calls for: minor.",
    card: "pr",
  },
  {
    title: "Merge",
    text: "semantic-git doesn't publish. Your release tool (semantic-release, release-please…) reads the same file to pick the version and write the notes.",
    card: "pr",
  },
];

const configLines: Seg[][] = [
  [{ t: "{", c: "dim" }],
  [{ t: '  "$schema"', c: "dim" }, { t: ": ", c: "dim" }, { t: '"https://marcllobet.github.io/semantic-git/schema.json"', c: "dim" }, { t: ",", c: "dim" }],
  [{ t: '  "types"', c: "dim" }, { t: ": {", c: "dim" }],
  [{ t: '    "feat"', c: "type" }, { t: ": { ", c: "dim" }, { t: '"description"', c: "dim" }, { t: ": ", c: "dim" }, { t: '"Features"', c: "dim" }, { t: ", ", c: "dim" }, { t: '"release"', c: "dim" }, { t: ": ", c: "dim" }, { t: '"minor"', c: "ok" }, { t: " },", c: "dim" }],
  [{ t: '    "fix"', c: "type" }, { t: ": { ", c: "dim" }, { t: '"description"', c: "dim" }, { t: ": ", c: "dim" }, { t: '"Bug fixes"', c: "dim" }, { t: ", ", c: "dim" }, { t: '"release"', c: "dim" }, { t: ": ", c: "dim" }, { t: '"patch"', c: "ok" }, { t: " }", c: "dim" }],
  [{ t: "  },", c: "dim" }],
  [{ t: '  "skip"', c: "dim" }, { t: ": [", c: "dim" }, { t: '"dependabot"', c: "dim" }, { t: "]", c: "dim" }],
  [{ t: "}", c: "dim" }],
];

const huskyLines: Seg[][] = [
  [{ t: "git semantic check-message " }, { t: '"$1"', c: "ok" }],
];

const workflowLines: Seg[][] = [
  [{ t: "name: Semantic git", c: "dim" }],
  [{ t: "on:", c: "dim" }],
  [{ t: "  pull_request:", c: "dim" }],
  [{ t: "    types: [opened, edited, synchronize]", c: "dim" }],
  [{ t: "permissions:", c: "dim" }],
  [{ t: "  contents: read", c: "dim" }],
  [{ t: "jobs:", c: "dim" }],
  [{ t: "  check:", c: "dim" }],
  [{ t: "    runs-on: ubuntu-latest", c: "dim" }],
  [{ t: "    steps:", c: "dim" }],
  [{ t: "      - uses: actions/checkout@v7", c: "dim" }],
  [{ t: "      - uses: " }, { t: "MarcLlobet/semantic-git@v1", c: "ok" }],
];

const active = ref(-1);
const done = ref<Entry[]>([]);
const typing = ref<string | null>(null);
const stepEls = ref<HTMLElement[]>([]);
let observer: IntersectionObserver | null = null;
let token = 0;
let reduced = false;

const entriesUpTo = (i: number) => steps.slice(0, i + 1).flatMap((s) => s.term ?? []);
const card = computed(() => {
  for (let i = active.value; i >= 0; i--) if (steps[i].card) return steps[i].card;
  return null;
});
// 0: a careless title, 1: the right one, 2: merged
const phase = computed(() => Math.max(0, active.value - 6));
// From the pull request on, the terminal makes room for what matters there.
// What the caption of the stage says (on a phone, the steps' own text is a spacer).
const current = computed(() => steps[Math.max(active.value, 0)]);
const showTerm = computed(() => card.value !== "pr");

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

async function enter(now: number, prev: number) {
  const mine = ++token;
  typing.value = null;
  if (reduced || now < prev || now - prev !== 1) {
    done.value = entriesUpTo(now);
    return;
  }
  done.value = entriesUpTo(prev);
  for (const entry of steps[now].term ?? []) {
    typing.value = "";
    for (const ch of entry.cmd) {
      if (mine !== token) return;
      typing.value += ch;
      await sleep(26);
    }
    await sleep(260);
    if (mine !== token) return;
    done.value = [...done.value, entry];
    typing.value = null;
    await sleep(380);
  }
}

watch(active, (now, prev) => {
  if (now >= 0) enter(now, prev);
});

onMounted(async () => {
  reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  await nextTick();
  observer = new IntersectionObserver(
    (entries) => {
      for (const e of entries) {
        if (e.isIntersecting) active.value = stepEls.value.indexOf(e.target as HTMLElement);
      }
    },
    // The line that decides the step: the middle of the screen.
    { rootMargin: "-45% 0px -50% 0px" },
  );
  stepEls.value.forEach((el) => observer?.observe(el));
});
onBeforeUnmount(() => {
  token++;
  observer?.disconnect();
});
</script>

<template>
  <section class="story" aria-label="From a branch to a release">
    <div class="grid">
      <ol class="steps">
        <li
          v-for="(s, i) in steps"
          :key="i"
          :ref="(el) => { if (el) stepEls[i] = el as HTMLElement; }"
          class="step"
          :class="{ on: i === active, past: i < active }"
        >
          <span class="n">{{ i + 1 }}</span>
          <h3>{{ s.title }}</h3>
          <p>{{ s.text }}</p>
        </li>
      </ol>

      <div class="stage" aria-hidden="true">
        <div class="progress">
          <span v-for="(s, i) in steps" :key="i" :class="{ on: i <= active }"></span>
        </div>

        <div class="caption">
          <span class="count">{{ Math.max(active, 0) + 1 }} / {{ steps.length }}</span>
          <h3>{{ current.title }}</h3>
          <p>{{ current.text }}</p>
        </div>

        <div class="slot" :class="{ open: card }">
          <div class="slot-in">
            <Transition name="swap" mode="out-in">
              <div v-if="card === 'config'" key="config" class="pane">
                <p class="file">.semantic-git.json</p>
                <div v-for="(l, i) in configLines" :key="i" class="ln"><span v-for="(p, k) in l" :key="k" :class="p.c">{{ p.t }}</span></div>
              </div>
              <div v-else-if="card === 'husky'" key="husky" class="pane">
                <p class="file">.husky/commit-msg</p>
                <div v-for="(l, i) in huskyLines" :key="i" class="ln"><span v-for="(p, k) in l" :key="k" :class="p.c">{{ p.t }}</span></div>
              </div>
              <div v-else-if="card === 'workflow'" key="workflow" class="pane">
                <p class="file">.github/workflows/semantic-git.yml</p>
                <div v-for="(l, i) in workflowLines" :key="i" class="ln"><span v-for="(p, k) in l" :key="k" :class="p.c">{{ p.t }}</span></div>
              </div>
              <div v-else-if="card === 'pr'" key="pr" class="pane pr">
                <p class="file">
                  <span>Pull request · ABC-123/new-feature → main</span>
                  <span class="badge" :class="phase === 2 ? 'merged' : 'open'">{{ phase === 2 ? "Merged" : "Open" }}</span>
                </p>
                <Transition name="fade" mode="out-in">
                  <div :key="phase >= 1" class="pr-title">{{ phase >= 1 ? "feat(ABC-123): new feature" : "Add new stuff" }}</div>
                </Transition>
                <p class="sect">Commits · 1</p>
                <div class="commit">
                  <span class="ok">✔</span>
                  <span class="msg">feat(ABC-123): new feature</span>
                  <span class="dim">d41dff8</span>
                </div>
                <p class="sect">Checks</p>
                <div class="check" :class="phase === 0 ? 'fail' : 'pass'">
                  <span class="icon">{{ phase === 0 ? "✖" : "✔" }}</span>
                  <div>
                    <strong>Semantic git</strong> <span class="dim">/ check</span>
                    <Transition name="fade" mode="out-in">
                      <div v-if="phase === 0" key="bad" class="detail bad">
                        <div class="ln">✖ Invalid commit message: "Add new stuff"</div>
                        <div class="ln dim">  types: feat fix</div>
                      </div>
                      <div v-else key="good" class="detail ok">This pull request calls for a minor release.</div>
                    </Transition>
                  </div>
                </div>
                <Transition name="rise">
                  <div v-if="phase === 2" class="release">
                    <div class="ln dim">semantic-release · reads .semantic-git.json</div>
                    <div class="ln">The next release version is <span class="ok">1.5.0</span></div>
                    <div class="ln type">### Features</div>
                    <div class="ln">* <strong>ABC-123:</strong> new feature</div>
                  </div>
                </Transition>
              </div>
            </Transition>
          </div>
        </div>

        <div v-if="showTerm" class="pane term">
          <p class="file">terminal</p>
          <div class="lines">
            <template v-for="(e, i) in done" :key="i">
              <div class="ln"><span class="dim">$</span> {{ e.cmd }}</div>
              <div v-for="(l, j) in e.out ?? []" :key="j" class="ln"><span v-for="(p, k) in l" :key="k" :class="p.c">{{ p.t }}</span></div>
            </template>
            <div v-if="typing !== null" class="ln"><span class="dim">$</span> {{ typing }}<span class="cursor">▍</span></div>
            <div v-else-if="done.length === 0" class="ln"><span class="dim">$</span> <span class="cursor">▍</span></div>
          </div>
        </div>
        <span class="hint" :class="{ gone: active >= 1 }" aria-hidden="true">Scroll <span class="arrow">↓</span></span>
      </div>
    </div>
  </section>
</template>

<style scoped>
.story {
  margin: 8px auto 24px;
  max-width: 1080px;
  padding: 0 24px;
  font-family: var(--vp-font-family-base);
}
.grid {
  display: grid;
  grid-template-columns: minmax(0, 1fr) minmax(0, 560px);
  gap: 48px;
  align-items: start;
}
.steps {
  list-style: none;
  margin: 0;
  padding: 0;
}
.step {
  position: relative;
  min-height: 64vh;
  display: flex;
  flex-direction: column;
  justify-content: center;
  padding-left: 56px;
  opacity: 0.32;
  transition: opacity 0.5s ease;
}
.step:last-child {
  /* keeps the stage in place while the last step is in the middle */
  margin-bottom: 36vh;
}
.step.on {
  opacity: 1;
}
.step.past {
  opacity: 0.5;
}
.n {
  position: absolute;
  left: 0;
  top: 50%;
  transform: translateY(-50%);
  width: 34px;
  height: 34px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-family: var(--vp-font-family-mono);
  font-size: 14px;
  border: 1.5px solid var(--sg-term-line);
  color: var(--vp-c-text-2);
  transition: all 0.5s ease;
}
.step.on .n {
  background: var(--sg-teal);
  border-color: var(--sg-teal);
  color: var(--vp-c-bg);
  transform: translateY(-50%) scale(1.12);
}
.step h3 {
  margin: 0 0 6px;
  font-size: 24px;
  letter-spacing: -0.02em;
  line-height: 1.2;
  border: 0;
  padding: 0;
}
.step p {
  margin: 0;
  font-size: 17px;
  color: var(--vp-c-text-2);
}

.hint {
  text-align: center;
  transition: opacity 0.4s ease;
  font-family: var(--vp-font-family-mono);
  font-size: 13px;
  color: var(--sg-teal);
}
.hint.gone {
  opacity: 0;
}
.caption {
  display: none;
}
.hint .arrow {
  display: inline-block;
  animation: nudge 1.4s ease-in-out infinite;
}
@keyframes nudge {
  50% {
    transform: translateY(5px);
  }
}

.stage {
  position: sticky;
  top: calc(var(--vp-nav-height, 64px) + 24px);
  height: min(620px, calc(100vh - var(--vp-nav-height, 64px) - 48px));
  display: flex;
  flex-direction: column;
  gap: 10px;
  font-family: var(--vp-font-family-mono);
  font-size: 13px;
  line-height: 1.6;
}
.progress {
  display: flex;
  gap: 4px;
}
.progress span {
  flex: 1;
  height: 3px;
  border-radius: 2px;
  background: var(--sg-term-line);
  transition: background 0.5s ease;
}
.progress span.on {
  background: var(--sg-teal);
}

.slot {
  display: grid;
  grid-template-rows: 0fr;
  opacity: 0;
  transition:
    grid-template-rows 0.55s cubic-bezier(0.22, 1, 0.36, 1),
    opacity 0.4s ease;
}
.slot.open {
  grid-template-rows: 1fr;
  opacity: 1;
}
.slot-in {
  min-height: 0;
  overflow: hidden;
}

.pane {
  background: var(--sg-term-bg);
  border: 1px solid var(--sg-term-line);
  border-radius: 8px;
  padding: 10px 16px 14px;
  color: var(--vp-c-text-1);
}
.file {
  margin: 0 0 8px;
  padding-bottom: 6px;
  border-bottom: 1px solid var(--sg-term-line);
  font-size: 12px;
  color: var(--vp-c-text-2);
  display: flex;
  justify-content: space-between;
  gap: 12px;
}
.ln {
  white-space: pre-wrap;
  word-break: break-word;
}
.dim {
  color: var(--vp-c-text-2);
}
.type {
  color: var(--sg-amber);
  font-weight: 700;
}
.ok {
  color: var(--sg-teal);
  font-weight: 700;
}
.bad {
  color: var(--sg-red);
}

.term {
  flex: 1 1 0;
  min-height: 150px;
  display: flex;
  flex-direction: column;
}
.lines {
  flex: 1;
  min-height: 0;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  justify-content: flex-end;
}
.cursor {
  color: var(--sg-teal);
  animation: blink 1s steps(1) infinite;
}
@keyframes blink {
  50% {
    opacity: 0;
  }
}

.pr .badge {
  align-self: flex-start;
  white-space: nowrap;
  padding: 0 8px;
  border-radius: 999px;
  font-size: 11px;
  transition:
    background 0.5s ease,
    color 0.5s ease;
}
.badge.open {
  background: var(--sg-term-line);
  color: var(--vp-c-text-1);
}
.badge.merged {
  background: #8250df;
  color: #fff;
}
.pr-title {
  font-family: var(--vp-font-family-base);
  font-size: 17px;
  font-weight: 600;
  margin: 4px 0 10px;
}
.check {
  display: flex;
  gap: 10px;
  padding: 8px 10px;
  border-radius: 6px;
  border: 1px solid var(--sg-term-line);
  transition:
    border-color 0.5s ease,
    background 0.5s ease;
}
.check .icon {
  font-weight: 700;
  transition: color 0.4s ease;
}
.check.fail {
  border-color: var(--sg-red);
}
.check.fail .icon {
  color: var(--sg-red);
}
.check.pass {
  border-color: var(--sg-teal);
}
.check.pass .icon {
  color: var(--sg-teal);
}
.detail {
  margin-top: 2px;
}
.sect {
  margin: 12px 0 4px;
  font-size: 11px;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  color: var(--vp-c-text-2);
}
.commit {
  display: flex;
  gap: 10px;
  padding: 6px 10px;
  border: 1px solid var(--sg-term-line);
  border-radius: 6px;
}
.commit .msg {
  flex: 1;
  min-width: 0;
}
.release {
  margin-top: 10px;
  padding-top: 8px;
  border-top: 1px dashed var(--sg-term-line);
}

/* Transitions */
.swap-enter-active,
.swap-leave-active,
.fade-enter-active,
.fade-leave-active {
  transition:
    opacity 0.3s ease,
    transform 0.3s ease;
}
.swap-enter-from,
.fade-enter-from {
  opacity: 0;
  transform: translateY(8px);
}
.swap-leave-to,
.fade-leave-to {
  opacity: 0;
  transform: translateY(-8px);
}
.rise-enter-active {
  transition:
    opacity 0.6s ease 0.15s,
    transform 0.6s cubic-bezier(0.22, 1, 0.36, 1) 0.15s;
}
.rise-enter-from {
  opacity: 0;
  transform: translateY(14px);
}

/*
  A phone: same markup. The stage fills the screen and carries the title and text of
  the current step; the steps are only the distance to scroll, still there for a screen reader.
*/
@media (max-width: 859px) {
  .story {
    --stage-h: calc(100vh - var(--vp-nav-height, 56px) - 8px);
    padding: 0 16px;
  }
  @supports (height: 100svh) {
    .story {
      --stage-h: calc(100svh - var(--vp-nav-height, 56px) - 8px);
    }
  }
  .grid {
    grid-template-columns: minmax(0, 1fr);
    gap: 0;
  }
  .stage {
    order: -1;
    z-index: 2;
    height: var(--stage-h);
    /* the steps start under the stage, not after it */
    margin-bottom: calc(-1 * var(--stage-h));
    padding: 10px 0 8px;
    background: var(--vp-c-bg);
    top: var(--vp-nav-height, 56px);
    font-size: 12px;
  }
  .caption {
    display: block;
    min-height: 8.6em;
  }
  .caption .count {
    font-family: var(--vp-font-family-mono);
    font-size: 12px;
    color: var(--sg-teal);
  }
  .caption h3 {
    margin: 2px 0 4px;
    border: 0;
    padding: 0;
    font-family: var(--vp-font-family-base);
    font-size: 20px;
    line-height: 1.2;
    letter-spacing: -0.02em;
  }
  .caption p {
    margin: 0;
    font-family: var(--vp-font-family-base);
    font-size: 14px;
    line-height: 1.45;
    color: var(--vp-c-text-2);
  }
  /* as tall as what it prints, and no taller than the room left */
  .term {
    flex: 0 1 auto;
    min-height: 170px;
  }
  .lines {
    flex: 0 1 auto;
  }
  .step {
    min-height: 52vh;
    padding: 0;
    opacity: 1;
  }
  .step:last-child {
    margin-bottom: 30vh;
  }
  .step > * {
    position: absolute;
    width: 1px;
    height: 1px;
    overflow: hidden;
    clip: rect(0 0 0 0);
    white-space: nowrap;
  }
}

@media (prefers-reduced-motion: reduce) {
  .step,
  .n,
  .slot,
  .progress span,
  .badge,
  .check,
  .check .icon,
  .swap-enter-active,
  .swap-leave-active,
  .fade-enter-active,
  .fade-leave-active,
  .rise-enter-active {
    transition: none;
  }
  .cursor,
  .hint .arrow {
    animation: none;
  }
}
</style>
