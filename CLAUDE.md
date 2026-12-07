# mike.jacobi.fm

Mike Jacobi's personal site: an opener, a list of writing, an About page and a resume.
Claude maintains it end to end. Content changes go through the skills in `.claude/skills/`:

- `new-post`: write and publish a post (or link an external one)
- `update-resume`: change the resume, regenerate the PDF, keep the rest of the site consistent
- `publish`: build, preview, commit, push, and confirm the live site updated

## How it's built

Plain Jekyll, no theme. Everything that affects the page is in this repo.

| Path | What it is |
|---|---|
| `_config.yml` | Site settings. `theme: null` is deliberate: without it GitHub Pages adds its default theme. |
| `_layouts/default.html` | Page shell: head, header nav (Writing / About / Resume), footer |
| `_layouts/post.html` | Post page |
| `_layouts/page.html` | Plain page (About). Front matter `image:` shows a portrait above the title. |
| `_layouts/external.html` | Stub for posts hosted elsewhere; redirects to `external_url` |
| `_includes/footer.html` | Footer links |
| `assets/css/site.css` | The only stylesheet. Includes `@media print` rules used for the resume PDF. |
| `index.html` | Home: opener paragraph plus the post list |
| `about.md` | About page; the only place the portrait appears |
| `resume.html` | `/resume/`, rendered from `_data/resume.yml` |
| `_data/resume.yml` | Source of truth for the resume |
| `resume.pdf` | Generated. Never edit by hand; run `scripts/build-resume-pdf.sh` |
| `_posts/` | Posts. `YYYY-MM-DD-slug.md` |
| `assets/` | Images, one folder per post where there are several |

Post URLs are `/:year/:month/:day/:title.html` and must not change: older posts are linked from elsewhere.

## Local setup

Ruby 3.3 from Homebrew, matching the GitHub Pages build (macOS's own Ruby 2.6 is too old, Ruby 4 is too new for the `github-pages` gem). Gems install into `vendor/bundle` (git-ignored).

```bash
export LANG=en_US.UTF-8 PATH=/opt/homebrew/opt/ruby@3.3/bin:$PATH
bundle install            # once
bundle exec jekyll build  # check for errors
bundle exec jekyll serve  # http://localhost:4000
```

In the Claude desktop app the preview server is the `personal-site` entry in `/Users/jacobi/Projects/.claude/launch.json`.

Google Analytics (`G-GRPRD4R0DC`) only loads in production builds, so local previews don't count as visits.

## Hosting

- **GitHub Pages** builds and serves the `master` branch of `mikerjacobi/mikerjacobi.github.io` (legacy branch build, no Actions workflow). A push to `master` is a deploy; it's live in 1–2 minutes.
- **Custom domain** is `mike.jacobi.fm`, set in the repo's Pages settings and mirrored in the `CNAME` file. Change it with the API, not by editing `CNAME` alone:
  `gh api -X PUT repos/mikerjacobi/mikerjacobi.github.io/pages -f cname=<domain>`
- **HTTPS** certificate is issued by GitHub (Let's Encrypt) and renews automatically; HTTPS is enforced.
- Check build status: `gh api repos/mikerjacobi/mikerjacobi.github.io/pages/builds/latest --jq '.status, .error.message'`
- Force a rebuild: `gh api -X POST repos/mikerjacobi/mikerjacobi.github.io/pages/builds`
- Git pushes use HTTPS with the `gh` credential helper (the old SSH key is not authorized).

## DNS

- `jacobi.fm` is registered with and served by **Cloudflare**.
- One record: `mike.jacobi.fm CNAME mikerjacobi.github.io`, **DNS only (not proxied)**. Proxying it would break GitHub's certificate issuance.
- CLI: `~/go/bin/flarectl`, with the API token in `~/.cloudflare_token` (Zone DNS edit, jacobi.fm only):
  ```bash
  CF_API_TOKEN=$(cat ~/.cloudflare_token) ~/go/bin/flarectl dns list --zone jacobi.fm
  ```
- `mike.jaqobi.com` (Route 53, AWS) was the old domain. It is being left to expire and no longer serves the site.

## Writing rules

The site should read as written by a person: professional, plain, understated.

- First person, Mike's voice. Match the existing posts: direct, concrete, a little informal.
- Never invent facts about Mike's work, dates, titles, or results. If something is missing, ask.
- No marketing language or filler ("leverage", "delve", "cutting-edge", "seamless", "passionate about", "In today's fast-paced…").
- No emoji, no exclamation-heavy enthusiasm, no closing summary paragraphs that restate the post.
- Prefer commas and periods to em dashes. Prefer short paragraphs to bullet lists in posts.
- Keep design changes in the same spirit: one serif for reading, small sans for metadata, one muted link color, no decoration.
