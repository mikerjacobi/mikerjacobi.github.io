---
name: update-resume
description: Update Mike's resume on mike.jacobi.fm (new job, title change, new bullets, skills, projects) and regenerate resume.pdf. Use for any change to work history or to how the resume reads.
---

# Update the resume

The resume has one source of truth: `_data/resume.yml`. `/resume/` renders it, and `resume.pdf` is printed from that page. Never edit `resume.pdf` directly.

## 1. Edit the data

- Add or change entries in `_data/resume.yml`. Experience is newest first. Dates are `Mon YYYY`; the current job's `end` is `Present`.
- When a job ends, set its `end` and add the new role above it.
- Bullets start with a past-tense verb (present tense for the current job), name the concrete system or result, and stay one line where possible.
- Use only facts Mike gives you. If a title, date or claim is unclear, ask.
- No phone number on the public resume unless Mike asks for one.

## 2. Keep the rest of the site consistent

When the current job or title changes, also update:
- the opener in `index.html`
- the first paragraph of `about.md`
- `tagline` and `description` in `_config.yml`, and the `description` in `about.md` and `resume.html` front matter, if they mention the role
- `assets/social-card.png`, the link-preview image, which shows the tagline (regenerate with `scripts/build-icons.sh`)

## 3. Regenerate the PDF

```bash
./scripts/build-resume-pdf.sh
```

The script builds the site, serves it locally, and prints `/resume/` with headless Chrome. Then read `resume.pdf` and check:
- It is at most 2 pages, with no widowed headings or lone lines at the top of a page.
- The contact line and dates look right.

If it runs to 3 pages, tighten bullets first. Adjust the `@media print` rules in `assets/css/site.css` only after that.

## 4. Publish

Show Mike the changes and the PDF, get his OK, then follow the `publish` skill. Afterwards confirm `https://mike.jacobi.fm/resume/` and `https://mike.jacobi.fm/resume.pdf` both show the new version.
