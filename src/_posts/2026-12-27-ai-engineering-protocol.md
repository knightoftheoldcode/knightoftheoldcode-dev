---
layout: post
title: "Vibe Code the Spikes, Engineer the Rest"
description: "The protocol I use for building with AI agents: one question to pick a mode, seven stages for the work that has to last, and where I still fall short of it."
date: 2026-12-27 21:45:00 -0700
categories: engineering
---

I like vibe coding. Describe a thing, watch it appear, poke at it, throw it away. For finding out whether an idea works at all, it's hard to beat.

I also don't want to maintain any of it.

So I wrote down a protocol for working with AI agents. It's version 0.1, it doesn't have a proper name yet, and this site is one of the places I'm trying it out. Here's how it works, with examples from the [repo](<%= site.metadata.repo %>) you can check.

## One question first

Before starting, I ask: **will this code be kept?**

**If not, it's a spike.** Trying out an API, proving an idea, a demo. Vibe code freely, with a time limit. Mine is 60 minutes by default. A spike never gets merged. What comes out of it is a short note: what I learned, and what I'd do for real.

**If so, it's a build.** Anything that ships, touches money or security, or has to be maintained by someone. It goes through the stages below.

> If a spike turns out to be worth keeping, rebuild it. Don't clean it up. Cleaning up means defending decisions nobody actually made.
{: .gotcha}

## The seven stages

The split is the same all the way through. The human owns judgment: the problem, the trade-offs, what "done" means, and every merge. The AI owns breadth: research, options, drafts, tests, and arguing with the plan.

1. **Frame.** I state the problem, the limits and what "done" looks like. The AI asks the questions that expose the gaps. It ends with an issue.
2. **Research.** The AI gathers options, prior art and current docs, with sources. I pick a direction.
3. **Design.** The AI drafts the design, then argues against it. I make the call, and the trade-offs get written down.
4. **Plan.** The AI cuts the work into slices, each small enough for one pull request. I approve them.
5. **Build.** One slice at a time, tests first. I review every diff.
6. **Verify.** A fresh session reviews the work, with no memory of having written it. CI has to pass. I run the result myself.
7. **Ship and record.** The AI drafts the pull request and the docs. I merge, and what we learned goes back into the repo.

Most of that is just engineering. The AI didn't change what good work looks like. It changed how fast you can ship it.

## The guardrails

- **Don't merge code you can't explain.** If I can't say what a line does, it isn't done.
- **The AI proposes, the human decides.** That goes double for new dependencies and anything that can't be undone.
- **No secrets in prompts or context files.** No client data either.
- **Look up current facts.** Versions, APIs and prices come from the docs, not the model's memory.
- **Two loops and stop.** If the AI gets stuck on the same problem twice, I reframe it or take over.

## What it looks like here

**A check has to prove it can fail.** When the accessibility, link and performance checks went in (#37), each one was run against a deliberately broken copy of the site: faint text, a dead link, a 200 KB script. A check that has only ever passed hasn't told you much.

**Rules become tests.** Every visible page on this site gets a share card. That's written in the README, but a test also fails if a page is missing one (#51). Agents and people both forget what's in a README.

**Drafts get checked against the record.** The draft of [my first post](<%= relative_url '/posts/building-this-site-in-public/' %>) said seven pull requests in one place. The git history said six (#35). It was a small mistake, stated with total confidence, which is exactly the kind to look for.

**Pull requests say what they don't cover.** #37 says that a person still has to do a keyboard pass and a screen reader pass. A green check mark is easy to read as "done", so the gap gets written down next to it.

## Where I fall short

A protocol post that claims a perfect record would be the hype I complained about last time. So, from this repo:

- **The slices aren't always small.** The brand restyle (#46) added about 2,000 lines. Nearly half of that was one generated file, but it was still too much for one pull request.
- **The fresh review doesn't leave a trail.** You won't find one recorded on the pull requests here. If it isn't written down, you have no reason to believe it happened.
- **I don't have numbers yet.** I'd like to tell you how much time this saves and how many defects slip through. I haven't logged enough sessions to say, so I won't.

## Try it

You don't need my tools for this. Start with the question: will this code be kept? Then hold yourself to the answer, especially an hour into a spike that's going well.

If you do one more thing, write the issue before you open the agent. If you can't say what "done" looks like, the AI can't either. It just won't mention it.
