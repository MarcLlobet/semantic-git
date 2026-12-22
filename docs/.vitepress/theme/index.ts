import DefaultTheme from "vitepress/theme";
import { h } from "vue";
import "@fontsource-variable/instrument-sans";
import "@fontsource/commit-mono/400.css";
import "@fontsource/commit-mono/700.css";
import HeroLog from "./HeroLog.vue";
import "./custom.css";

export default {
  extends: DefaultTheme,
  Layout: () =>
    h(DefaultTheme.Layout, null, { "home-hero-image": () => h(HeroLog) }),
};
