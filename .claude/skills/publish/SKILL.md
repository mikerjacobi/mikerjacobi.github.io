---
name: publish
description: Build, preview, commit, push and verify a change to mike.jacobi.fm. Use whenever a change to the site is ready to go live, and to check that the live site matches the repo.
---

# Publish

Hosting details are in `CLAUDE.md` under **Hosting**. In short: a push to `master` deploys through GitHub Pages.

## 1. Build and preview

```bash
export LANG=en_US.UTF-8 PATH=/opt/homebrew/opt/ruby@3.3/bin:$PATH
bundle exec jekyll build
```

The build must finish with no errors or warnings. Then preview locally (the `personal-site` server, or `bundle exec jekyll serve`) and look at every page the change touches, in light and dark mode and at mobile width. If the resume changed, regenerate the PDF first (see `update-resume`).

## 2. Commit and push

Only with Mike's OK for this change.

```bash
git status            # nothing unexpected; never commit vendor/, _site/ or .jekyll-cache/
git add <files>
git commit -m "<what changed, plainly>"
git push origin master
```

If the push is rejected, `git pull --rebase origin master` first. GitHub sometimes commits to `master` itself, for example `CNAME` when the domain changes.

## 3. Wait for the Pages build

```bash
for i in $(seq 1 30); do
  s=$(gh api repos/mikerjacobi/mikerjacobi.github.io/pages/builds/latest --jq .status)
  echo "$s"; [ "$s" = built ] || [ "$s" = errored ] && break; sleep 10
done
gh api repos/mikerjacobi/mikerjacobi.github.io/pages/builds/latest --jq '.commit[:7], .error.message'
```

The build's commit must match `git rev-parse --short HEAD`. If it `errored`, read `.error.message`, fix it, and push again.

## 4. Verify live

Fetch the changed pages from `https://mike.jacobi.fm` (add `?v=$RANDOM` to bypass the CDN cache) and confirm the change is there. Report the live URLs to Mike.
