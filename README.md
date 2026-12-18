<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset=".github/assets/kotoc-mark.svg">
    <img src=".github/assets/kotoc-mark-light.svg" alt="Knight of the Old Code: a heater shield holding a terminal prompt" width="64">
  </picture>
</p>

<h1 align="center">knightoftheoldcode.dev</h1>

<p align="center">Blog, resume and portfolio, built in public from the first commit.</p>

<p align="center">A <a href="https://github.com/knightoftheoldcode">Knight of the Old Code</a> project · <a href="https://knightoftheoldcode.dev">knightoftheoldcode.dev</a></p>

---

The site of Knight of the Old Code: a seasoned engineer, 30 years in, showing how the old craft and the new AI tools fit together. Blog first, then the resume and portfolio.

Built in public from the first commit. Work starts as a GitHub issue, and each pull request closes one.

## Status

A plain blog on [Bridgetown](https://www.bridgetownrb.com) 2.2.2: the home page lists posts newest first, and each post has its own page at `/posts/<slug>/`. The styles are deliberately plain; the brand restyle comes after (#25).

## Run it locally

You need Ruby and Node at the versions in `.ruby-version` and `.node-version`. With [mise](https://mise.jdx.dev), `mise install` in the repo folder sets up both.

```sh
bundle install
npm install
bin/bridgetown start    # http://localhost:4000, rebuilds as you edit
```

Other commands:

```sh
bin/bridgetown deploy   # production build into output/
bin/bridgetown test     # build the site and run the Minitest suite in test/
```

If a command runs the wrong Ruby, check `ruby -v` in the repo folder. Scripts and non-interactive shells can pick up the system Ruby; `mise exec -- bin/bridgetown start` uses the pinned one.

## Fonts

The site uses licensed fonts from MB Type (Concourse, Equity, Triplicate). They are not in this repo. CI pulls them from a private store. Forks and local builds fall back to free stand-ins (Source Sans 3, Source Serif 4, Courier Prime), so the layout stays the same.

## How this repo is built

Built with AI help, in the open. Spikes get vibe-coded. Real work goes through issues, reviewed pull requests and CI. Decisions live in issues and PRs, review shows where the AI got it wrong, and commits keep their `Co-Authored-By` trailers.

## License

MIT for the code and the posts (see [LICENSE](LICENSE)). The licensed fonts are not included.
