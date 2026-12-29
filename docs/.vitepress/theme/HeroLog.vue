<!-- The home page's picture: one file, a command that writes the message, and a wrong one stopped. -->
<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref } from "vue";

type Part = { t: string; c?: string };
type Step = { cmd: string; tab?: boolean; out: Part[][] };

const steps: Step[] = [
  { cmd: "git fe", tab: true, out: [[{ t: "fetch  " }, { t: "feat", c: "ok" }]] },
  { cmd: "git feat add login", out: [[{ t: "feat(ABC-123):", c: "ok" }, { t: " add login" }]] },
  {
    cmd: 'git commit -m "added login"',
    out: [
      [{ t: '✖ Invalid commit message: "added login"', c: "bad" }],
      [{ t: "  types: feat fix", c: "dim" }],
    ],
  },
];

// Server-rendered, and for people who prefer no motion: everything, at once.
const done = ref<Step[]>(steps);
const typing = ref<string | null>(null);
const typingTab = ref(false);
let stopped = false;

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

async function play() {
  while (!stopped) {
    done.value = [];
    for (const step of steps) {
      typing.value = "";
      typingTab.value = false;
      for (const ch of step.cmd) {
        if (stopped) return;
        typing.value += ch;
        await sleep(55);
      }
      typingTab.value = !!step.tab;
      await sleep(step.tab ? 500 : 350);
      done.value = [...done.value, step];
      typing.value = null;
      await sleep(1100);
    }
    await sleep(4200);
  }
}

onMounted(() => {
  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
  play();
});
onBeforeUnmount(() => {
  stopped = true;
});
</script>

<template>
  <figure
    class="hero-log"
    role="img"
    aria-label="git feat add login writes feat(ABC-123): add login. A message that isn't in your types is rejected."
  >
    <div class="pane">
      <p class="file">.semantic-git.json</p>
      <pre><span class="dim">"types": {</span>
  <span class="type">"feat"</span><span class="dim">: { "release": "minor" },</span>
  <span class="type">"fix"</span><span class="dim">:  { "release": "patch" }</span>
<span class="dim">}</span></pre>
    </div>
    <div class="pane">
      <p class="file">ABC-123/login</p>
      <pre class="term"><template v-for="(step, i) in done" :key="i"><span class="dim">$</span> {{ step.cmd }}<span v-if="step.tab" class="dim">⇥</span>
<template v-for="(line, j) in step.out" :key="j"><span v-for="(p, k) in line" :key="k" :class="p.c">{{ p.t }}</span>
</template>
</template><template v-if="typing !== null"><span class="dim">$</span> {{ typing }}<span v-if="typingTab" class="dim">⇥</span><span class="cursor">▍</span></template></pre>
    </div>
  </figure>
</template>

<style scoped>
.term {
  min-height: calc(1.65em * 9);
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
@media (prefers-reduced-motion: reduce) {
  .cursor {
    animation: none;
  }
}
</style>
