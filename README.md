<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="brand/mark/kotoc-mark.svg">
    <img src="brand/mark/kotoc-mark-light.svg" alt="Knight of the Old Code: a heater shield holding a terminal prompt" width="64">
  </picture>
</p>

<h1 align="center">knightoftheoldcode.dev</h1>

<p align="center">Blog, resume and portfolio, built in public from the first commit.</p>

<p align="center">A <a href="https://github.com/knightoftheoldcode">Knight of the Old Code</a> project · <a href="https://knightoftheoldcode.dev">knightoftheoldcode.dev</a></p>

---

The site of Knight of the Old Code: a seasoned engineer, 30 years in, showing how the old craft and the new AI tools fit together. Blog first, then the resume and portfolio.

Built in public from the first commit. Work starts as a GitHub issue, and each pull request closes one.

## Status

A plain blog on [Bridgetown](https://www.bridgetownrb.com) 2.2.2: the home page lists posts newest first, and each post has its own page at `/posts/<slug>/`. It wears the Knight of the Old Code brand, amber on slate, in light and dark.

## Run it locally

You need Ruby and Node at the versions in `.ruby-version` and `.node-version`, any Python 3 for one test, and Chrome for builds, which draw the share cards with it (`bin/bridgetown start` doesn't need it). Set `CHROME_PATH` to use another Chromium. With [mise](https://mise.jdx.dev), `mise install` in the repo folder sets up both.

```sh
bundle install
npm install
bin/bridgetown start    # http://localhost:4000, rebuilds as you edit
```

Other commands:

```sh
bin/bridgetown deploy   # production build into output/
bin/bridgetown test     # build the site and run the Minitest suite in test/
bin/bridgetown lint     # RuboCop for Ruby, Biome for JS, CSS and JSON
bundle exec rubocop -a && npx biome check --write .   # fix what can be fixed safely

# These check the last production build in output/, so run deploy first
npm run check:accessibility   # axe and keyboard checks on every page (needs Chrome)
npm run check:links           # links within the site; add -- --external for the rest
npm run check:performance     # Lighthouse scores and page weight (needs Chrome)
```

If a command runs the wrong Ruby, check `ruby -v` in the repo folder. Scripts and non-interactive shells can pick up the system Ruby; `mise exec -- bin/bridgetown start` uses the pinned one.

## Deploys

GitHub Actions (`.github/workflows/site.yml`) lints, builds and tests every pull request and every push to `main`, and scans the whole git history for secrets with [gitleaks](https://github.com/gitleaks/gitleaks). Then it checks the built pages: accessibility (WCAG 2.2 AA), links, and a performance budget (the scripts and limits are in `checks/`). If all of that passes, it uploads the build to Cloudflare Pages:

- **Pull requests** get a preview deploy. Its URL lands in one PR comment that is edited on each push. Previews are public to anyone with the link; Cloudflare marks them `noindex`. PRs from forks build and test but don't deploy, so they never see the secrets.
- **Merges to `main`** deploy to production at https://knightoftheoldcode.dev.

The Cloudflare API token and account ID live only in the repo's Actions secrets (`CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`). Both come from the Cloudflare dashboard: the token is an API token with only the Pages: Edit permission on this one account, and the ID is that account's. Running the site locally needs neither. Until they are set, the deploy job skips the upload and the check stays green. The Pages project, domain and DNS are managed with Terraform in a separate infrastructure repo.

The build log in the footer comes from the same run: how long the build took, the lowest Lighthouse score of any category on the pages checked, and the count of production deploys that worked (previews say `preview`). The deploy job fills the numbers in with `scripts/build-log.js`, and stops if one is missing. Local builds leave the line out.

Links to other sites are checked weekly instead (`.github/workflows/external-links.yml`), so a site that is down never blocks a deploy.

`main` is protected: changes land by pull request once every check has passed, and force pushes are blocked. Dependabot opens version updates weekly (`.github/dependabot.yml`), and GitHub blocks pushes that contain a known kind of secret.

### Rolling back

1. **Fastest (seconds):** Cloudflare dashboard > Workers & Pages > `knightoftheoldcode-dev` > Deployments, find the last good production deployment, then its menu > **Rollback to this deployment**. Nothing in git changes, so do step 2 too, or the next merge redeploys the bad version.
2. **The lasting fix:** `git revert <bad commit>` on a branch, open a PR and merge it. CI deploys the reverted site to production.

Check afterwards: `curl -sI https://knightoftheoldcode.dev | head -1` returns 200, and the page shows what you expect.

## Brand

`brand/` is the single source for the mark and the design tokens. Small scripts write the files, so change the script and rerun it, never the output:

- `python3 brand/tokens/build-tokens.py` writes `tokens.css` and `tokens.json`: colors for both themes, type, space and motion. It fails if a color pair is too low in contrast. The site's CSS imports `tokens.css`.
- `python3 brand/mark/build-mark.py` writes the shield mark, the avatars and the site icons. It needs `rsvg-convert`, ImageMagick and Pillow.

### Post titles

Write the `title` in a post's front matter in title case: "Building This Site in Public". The post page, home page list, feed, link previews and share card all show it as written. The URL comes from the file name, so changing a title doesn't move the post.

### Pieces for posts

`/style-guide/` shows them all, and is there so the checks cover them. In Markdown:

````md
> Check that the secret isn't empty first.
{: .gotcha}

```ruby
puts "hello"
```
{: data-file="lib/hello.rb"}
````

Callouts are `.field-note` (a tip), `.gotcha` (a trap) and `.quest-log` (links to a series). A code block without `data-file` shows its language.

### Share cards

**The rule: every visible page gets a share card**, the picture social sites show with a link. Visible means any page not marked `noindex: true` in its front matter; the error pages and the style guide are. A test fails if a visible page has no card.

There is nothing to make by hand. The build draws each card (`plugins/builders/share_cards.rb` and `scripts/share-cards.js`) and saves it as `card.png` under the page's URL, such as `/posts/<slug>/card.png`:

- **Posts** show the title and first category.
- **Other pages** show the title and description.
- **The home page** shows the site's name and description.

To use another picture, set `image` in the page's front matter. Text too long for the card stops the build.

### Search engines

The build writes `sitemap.xml` (`src/sitemap.erb`) with every visible page, by the same rule as the share cards. Each page's date is the last commit that touched its file, so the build needs the whole git history, not a shallow clone. The titles, descriptions, link preview tags and structured data are in `src/_partials/_head.erb` and `plugins/builders/search.rb`. Give every page its own `title` and `description`: a test fails if two visible pages share one.

### Reporting a security problem

`/.well-known/security.txt` (`src/security.erb`) tells security researchers where to report a problem: GitHub's private vulnerability reporting on this repo. It has to expire within a year, so move `expires` forward before the date passes. A test fails once it has.

### Security headers

`src/_headers` sets the headers Cloudflare Pages sends with every response. The Content-Security-Policy allows only files from this site: no inline scripts or styles, no other origins, no frames. A post that needs more, such as a video, means changing the policy in the same PR. The browser checks serve the build with these headers and fail on anything the policy blocks. The local server, `bin/bridgetown start`, doesn't send them.

HSTS (`Strict-Transport-Security`) is set to a year. It skipped the usual slow steps up from five minutes because browsers already force HTTPS on every `.dev` domain. `includeSubDomains` waits until every subdomain is confirmed on HTTPS.

## Fonts

The brand's typefaces are Equity, Concourse and Triplicate, licensed from MB Type. They aren't on the site yet, and their files will never be in this repo. Until then the site uses free stand-ins, served from its own domain: Source Serif 4, Source Sans 3 and Courier Prime, from the [Fontsource](https://fontsource.org) npm packages (SIL Open Font License).

## How this repo is built

Built with AI help, in the open. Spikes get vibe-coded. Real work goes through issues, reviewed pull requests and CI. Decisions live in issues and PRs, review shows where the AI got it wrong, and commits keep their `Co-Authored-By` trailers.

The full process is in [Vibe Code the Spikes, Engineer the Rest](https://knightoftheoldcode.dev/posts/ai-engineering-protocol/).

## License

MIT for the code and the posts (see [LICENSE](LICENSE)). The licensed fonts are not included.
