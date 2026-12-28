---
layout: post
title: "Building This Site in Public"
description: "How knightoftheoldcode.dev went from an empty repo to a live, deployed blog in one evening, built with an AI agent and every step out in the open."
date: 2026-12-27 07:00:00 -0700
categories: building-in-public
---

This site went from an empty repo to a live blog in one evening. The first commit landed at 10:02 pm. The deploy pipeline merged at 1:32 am. In between were six pull requests, one AI agent, and a few places where the plan changed once it met the real work.

You can check all of it. The [repo](<%= site.metadata.repo %>) is public and has been since the first commit, so the issues, pull requests, CI runs and mistakes are all there. This post is the tour.

## Why build in public

I've been writing software since 1996. Most of what I build now, I build with AI agents, and most of what I read about that is either hype or a highlight reel. Neither one helps you figure out how the work actually goes.

So the rule for this site is simple: show the process, not just the result. If the agent wrote it, the commit says so. If I overruled it, the PR says why. If something broke, it's in the history.

## The rules of the road

The repo's README sums up how the work gets done:

> Built with AI help, in the open. Spikes get vibe-coded. Real work goes through issues, reviewed pull requests and CI.

In practice that means every change follows the same loop:

1. **An issue first.** It says what the work is and why. Nothing starts without one.
2. **A branch and a pull request.** The agent does most of the typing. The PR description explains what changed and how it was tested.
3. **CI and review.** The build and the tests run on every PR. I read the diff before anything merges.
4. **A squash merge** that closes the issue. Commits keep their `Co-Authored-By` trailer, so you can always tell which ones the AI helped write.

That loop sounds slow for a blog. It isn't. Five of the six PRs below merged within half an hour of being opened.

## The evening, PR by PR

Before writing any code, I seeded the repo with 18 "lifecycle" issues: the boring things a real site needs eventually, like branch protection, security headers, legal pages, monitoring and search console. They're a checklist I reuse on every project, so the boring work doesn't get forgotten after launch.

Then the actual build:

- **#27, the scaffold.** Stock [Bridgetown](https://www.bridgetownrb.com/) 2.2.2 with its SEO and testing options, plus the run steps in the README. The test was simple: a fresh clone builds and passes its tests.
- **#29, the README header.** The Knight of the Old Code mark, a little shield with a prompt in it, so the repo looks like it belongs to someone.
- **#30, the blog index and post layout.** Plain CSS, no framework.
- **#31, the About and now pages.**
- **#32, the feed.** An Atom feed at `/feed.xml`, because a blog without a feed isn't finished.
- **#33, the deploy pipeline.** GitHub Actions builds and tests the site, then deploys it to Cloudflare Pages. Every PR gets its own preview URL, posted as a comment that updates on each push. Pushes to `main` go to production.

After that, DNS moved off my old host and the domain started serving the new site over HTTPS.

## Where the plan changed

The original plan was to start from a Tailwind Plus template and port it to Bridgetown. When it came time to actually do it, that stopped making sense:

- The brand was going to replace its colors, type, header and footer anyway.
- Porting the React components to Bridgetown templates would cost more than it saved.
- The template's license would need a carve-out in a repo that's otherwise all MIT.

So the site uses plain CSS, and the template is just a layout reference: page width, how the article list looks, the post header. No code copied. The CSS variables already use the brand token names, so restyling later is mostly swapping values.

That's the kind of call I want to show here. The agent will happily carry out a plan. Noticing when the plan has gone stale is still my job.

## A mistake worth sharing

Here's one gotcha from the deploy setup. Secrets come out of my password manager on the command line and get piped into `gh secret set`. If the password manager read fails partway through a pipe, the pipe doesn't stop. `gh secret set` happily stores an **empty** secret, and nothing complains until a deploy fails with an auth error.

The fix is boring: read the value into a variable first, check it isn't empty, then set the secret. Boring fixes are the best kind. It's in my notes now so neither the agent nor I fall into it again.

## The evening by the numbers

- **Seven commits on `main`**, six of them squash-merged PRs.
- **27 issues**: 18 lifecycle issues, plus the feature work.
- **About three and a half hours** of active time in Claude Code on this site, brand work included. I track it from the session transcripts, with idle stretches cut out.

## Why it looks so plain

On purpose. This is v0. The brand already exists, amber on slate with that shield mark and a proper set of design tokens, but the site ships plain first and gets restyled after. That restyle will happen in public too, with its own issue and its own post.

## What's next

- **CI gates:** accessibility checks, link checks and Lighthouse budgets on every PR.
- **A build-log footer:** build time, Lighthouse score and deploy count, generated in CI.
- **More posts:** the engineering protocol I follow with AI agents, running agents off a git-backed notes vault, and the session handoff habit that cut most of my wasted tokens.

If you want to follow along, there's a [feed](<%= relative_url '/feed.xml' %>). Or just watch the [repo](<%= site.metadata.repo %>). Every step shows up there first.
