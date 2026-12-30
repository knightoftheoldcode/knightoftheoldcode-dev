# knightoftheoldcode.dev

The Knight of the Old Code site: blog first, then resume and portfolio, built with Bridgetown. Public repo: write commits, issues and docs for strangers.

## Vault

- Vault: `~/src/cvs/vault`, or `~/Dropbox/cvs/vault` on a machine not switched yet (GitHub: `curtisspendlove/cvs-vault`)
- Persona: Knight of the Old Code; git identity: kotoc
- Registry row: `projects/_project-index.md` in the vault
- Vault notes: `projects/kotoc-site/` (`overview.md`, `brand-plan.md`, `tasks.md`)

## Commands

Ruby and Node are pinned in `.ruby-version` and `.node-version`. If the shell picks up another Ruby, put `mise exec --` in front.

- Set up: `bundle install && npm install`
- Run: `bin/bridgetown start` (http://localhost:4000; add `--future` to see future-dated posts)
- Test: `bin/bridgetown test` (builds the site first; needs Chrome, Python 3 and the full git history)
- Lint: `bin/bridgetown lint`
- Fix lint: `bundle exec rubocop -a && npx biome check --write .`
- Production build: `BRIDGETOWN_ENV=production bin/bridgetown deploy`, into `output/`
- Check that build: `npm run check:accessibility`, `npm run check:links`, `npm run check:performance`. Run the production build first: a development build fails Lighthouse.

Run lint and tests before opening a PR. Merging to `main` deploys to production; the README covers deploys and rolling back.

## Brand

- `brand/` is the source for the mark and tokens. Edit the build scripts, never their outputs; the CSS takes every color, size and duration from the tokens.
- A new piece for posts goes on `/style-guide/` too, so the accessibility check covers it.
- Every visible page gets a share card; the build draws it. Pages not meant for readers or search engines set `noindex: true` and get none.

## Rules

- No secrets (GitHub Actions secrets only), no IPs, MACs, WiFi names, hostnames or client names. No day-job material.
- MB Type font files never get committed: they stay in `.gitignore` and CI pulls them from the private store.
- Work starts as a GitHub issue; the PR closes it.
- No em dashes. Never the word "delve".
