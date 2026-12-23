---
title: The changelog
---

# The changelog

The same commits, ready for your release notes:

```sh
git semantic changelog
```

```md
## 1.5.0 (2026-12-23)

### A new feature

- add login (ABC-2) (934c908)

### A bug fix

- handle null (ABC-1) (4fac427)

### Documentation only

- explain install (e5484c8)
```

Each type is a section, in the order of your config, and its description is the
heading. To get headings like *Features* and *Bug fixes*, write them as
descriptions:

```json
"feat": { "description": "Features", "release": "minor" },
"fix": { "description": "Bug fixes", "release": "patch" }
```

The ticket of each commit goes after it, and breaking changes come first, in their
own section.

Pass a range for something else than the commits since the latest tag:

```sh
git semantic changelog v1.3.0..v1.4.0
```
