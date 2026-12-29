---
layout: home
title: semantic-git

hero:
  name: semantic-git
  text: Your commit types, as git commands.
  tagline: One file. Your machine and your CI play by the same rules.
  actions:
    - theme: brand
      text: Get started
      link: /installation
    - theme: alt
      text: Read the guide
      link: /guide/first-commit
    - theme: alt
      text: GitHub
      link: https://github.com/MarcLlobet/semantic-git
---

<script setup>
import BeforeAfter from "./.vitepress/theme/BeforeAfter.vue";
import Story from "./.vitepress/theme/Story.vue";
</script>

<Story />

## Two doors. One file.

```mermaid
flowchart LR
  file[".semantic-git.json"]
  local["Your machine<br>git feat · commit hook"]
  ci["Your pull request<br>one line in CI"]
  file --> local
  file --> ci
```

Use either, or both. [How they fit together →](./two-doors.md)

## Less to install

<BeforeAfter />

[What you can drop →](./drop.md)

## Start

```sh
npm install --save-dev semantic-git
npx git-semantic init
```

<div class="badges">

[![npm version](https://img.shields.io/npm/v/semantic-git?logo=npm&color=0e7c86)](https://www.npmjs.com/package/semantic-git)
[![CI](https://img.shields.io/github/actions/workflow/status/MarcLlobet/semantic-git/ci.yml?branch=main&label=CI&logo=github)](https://github.com/MarcLlobet/semantic-git/actions/workflows/ci.yml)
[![zero dependencies](https://img.shields.io/badge/dependencies-0-0e7c86)](https://github.com/MarcLlobet/semantic-git/blob/main/package.json)
[![package size](https://img.shields.io/npm/unpacked-size/semantic-git?label=size&color=0e7c86)](https://www.npmjs.com/package/semantic-git)
[![bash 3.2+](https://img.shields.io/badge/bash-3.2%2B-4eaa25?logo=gnubash&logoColor=white)](./installation.md)
[![License: MIT](https://img.shields.io/github/license/MarcLlobet/semantic-git?color=0e7c86)](https://github.com/MarcLlobet/semantic-git/blob/main/LICENSE)

</div>
