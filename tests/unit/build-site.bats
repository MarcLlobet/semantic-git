#!/usr/bin/env bats

source "$BATS_TEST_DIRNAME/../test_helper.bash"

@test "build-site assembles a Jekyll source from the Markdown files" {
  cd "$REPO_ROOT"
  VERSION=9.9.9 run scripts/build-site.sh
  [ "$status" -eq 0 ]
  for f in index.md CHANGELOG.md CONTRIBUTING.md _config.yml assets/preview.png; do
    [ -s "_site/$f" ]
  done
  # every page has front matter and is wrapped so Liquid ignores `${{ }}` examples
  head -n 1 _site/index.md | grep -q '^---$'
  grep -q '{% raw %}' _site/index.md
  grep -q '{% endraw %}' _site/index.md
  # the version is injected and the image path works on the site
  grep -q 'v9.9.9' _site/_config.yml
  ! grep -q '__VERSION__' _site/_config.yml
  grep -q 'assets/preview.png' _site/index.md
  ! grep -q '\.github/preview\.png' _site/index.md
  rm -rf _site
}
