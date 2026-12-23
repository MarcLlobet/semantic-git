<!-- The home page's picture: a list of types becomes a command, then a commit. -->
<template>
  <figure class="hero-log" aria-label="From .semantic-git.json to a commit and a release">
    <div class="pane">
      <p class="file">.semantic-git.json</p>
      <pre><span class="dim">"types": {</span>
  <span class="type">"feat"</span>: <span class="dim">{ "release": "minor" },</span>
  <span class="type">"fix"</span>:  <span class="dim">{ "release": "patch" },</span>
  <span class="type">"feed"</span>: <span class="dim">"Changes to the content feed"</span>
<span class="dim">}</span></pre>
    </div>
    <div class="pane">
      <p class="file">terminal</p>
      <pre><span class="dim">$</span> git feed "add rss"
<span class="ok">feed:</span> add rss

<span class="dim">$</span> git commit -m "fixed stuff"
<span class="bad">✖ Invalid commit message</span>
<span class="dim">  types: feat fix feed</span>

<span class="dim">$</span> git log --oneline
<span class="sha">3f2a91c</span> <span class="ok">feed:</span> add rss
<span class="sha">8b07d44</span> <span class="ok">fix(ABC-123):</span> handle null
<span class="sha">c41e0f2</span> <span class="ok">feat:</span> dark mode

<span class="dim">$</span> npx semantic-release
<span class="ok">✔</span> Published release <span class="ok">1.5.0</span></pre>
    </div>
  </figure>
</template>
