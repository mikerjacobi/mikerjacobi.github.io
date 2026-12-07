---
name: new-post
description: Write and publish a new post on mike.jacobi.fm. Use when Mike wants to write up a project or publish notes on the site.
---

# New post

Read `CLAUDE.md` first, especially **Writing rules**.

## 1. Gather the material

Ask Mike for what you don't have. Don't fill gaps with guesses.
- What the post is about, and the one thing a reader should come away with
- The concrete details: what was built, with what, what went wrong, what worked
- Links, code, screenshots or images to include
- Whether he wants a full draft from notes, or light editing of something he wrote

If he gives you a draft, edit lightly and keep his wording. Don't rewrite his voice into yours.

## 2. Create the file

`_posts/YYYY-MM-DD-slug.md` using today's date (or the date he gives). The slug is lowercase, with words joined by `_` or `-`, matching nearby posts. Front matter:

```yaml
---
title: Short, Plain Title
description: One sentence for the home page list and link previews.
---
```

- The layout defaults to `post`; don't set it.
- The opening paragraph should stand on its own, because it's the excerpt if `description` is missing.
- Images go in `assets/<slug>/` and are referenced as `/assets/<slug>/name.jpg`, with real `alt` text. Keep each under ~250 KB: resize to at most 1600px (`sips -Z 1600 file`), then compress screenshots with `pngquant --quality 70-92 --ext .png --force file.png` and photos with `ffmpeg -i in.jpg -q:v 4 out.jpg`.
- Code blocks use fenced Markdown with a language tag.
- Short clips: an MP4 in `<video src="..." autoplay loop muted playsinline aria-label="..."></video>`, never a GIF (`ffmpeg -i in.gif -c:v libx264 -crf 28 -pix_fmt yuv420p -movflags +faststart -an out.mp4`). A site-wide script lets readers click to pause and stops autoplay for reduced-motion users.
- YouTube: `<iframe src="https://www.youtube.com/embed/ID" allowfullscreen></iframe>`. The CSS sizes it.

## 3. Review

Re-read the post against the writing rules. Check especially for invented specifics, filler words, em dashes, and a closing recap paragraph. Show Mike the draft (or the diff) and get his OK before publishing.

## 4. Publish

Follow the `publish` skill. Then confirm the post's live URL loads and that it appears at the top of the home page.
