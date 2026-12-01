# Agent notes

Conventions for working in this repo (the VelvetKit gem itself — for building
UI *with* an installed VelvetKit, see the app's own `docs/velvetkit.md`,
written by `velvetkit:ai`).

## Where things live

- `registry/` is the only source of truth: every component, its Stimulus
  controller, its locale strings, its test and its Lookbook preview.
- `site/` is the docs app at velvetkit.com. Everything under
  `site/app/components/ui/` and `site/app/javascript/controllers/ui/` is
  **generated, gitignored, and not the thing to edit** — it's a plain copy
  made by `bin/rails generate velvetkit:add <name>` (or `site/bin/sync-kit`
  for everything at once), and it goes stale the moment `registry/` changes
  underneath it. After editing a component, re-run the generator from
  `site/` before expecting the docs site to reflect it:

  ```
  cd site && bin/rails generate velvetkit:add <name> --force --skip-tests --skip-previews --skip-packages --quiet
  ```

  (`--skip-previews`: Lookbook reads previews straight from
  `registry/test/components/previews` — see `config/application.rb` in
  `site/` — so a copy under `site/test/` is always dead weight.)
- `lib/velvetkit/registry.rb` is what actually resolves a component's files,
  dependencies, controllers and npm packages. Read it before assuming
  something needs to be declared by hand.

## Adding or changing a component

`registry/components.yml` needs only a `description:` for a new component.
Everything else — which other components it renders, which Stimulus
controller and npm packages it needs — is discovered by scanning the
component's own source for two patterns, so **don't hand-list what's already
inferable, and don't break the patterns the scanner depends on**:

- `UI::ClassName` anywhere in the `.rb`/`.html.erb` (outside a comment) marks
  a dependency on that component.
- `data-controller: "ui--some-name"` (or any `ui--xxx` string) maps to
  `app/javascript/controllers/ui/some_name_controller.ts`; an `import …
  from './_internal/x.js'` inside that controller pulls in the shared helper
  at `app/javascript/controllers/ui/_internal/x.ts`.

Files for a component named `thing`:

- `registry/app/components/ui/thing.rb` + `thing.html.erb` — or a `thing/`
  subdirectory (`thing/sub_part.rb` → `UI::Thing::SubPart`) for a compound
  component with more than one piece, the way `dialog/`, `sheet/`, `tabs/`
  and `toast/` do.
- Styling via `UI::Base.variants(base:, variants:, defaults:)` and `cn()`
  (tailwind-merge) — look at a sibling component close to what you're
  building (`alert.rb`/`banner.rb` for a simple one, `sheet/content.rb` for a
  side-variant one) rather than inventing a new shape.
- Focus rings use `UI::Base::FOCUS_RING`, on `:focus` rather than
  `:focus-visible`: the ring shows on click as well as on Tab. That's the
  kit's signature, not a bug, and the docs site keeps it on a clicked link
  across visits (`site/app/javascript/focus_carry.js`). Don't move a
  component to `:focus-visible` or drop its ring without the maintainer's
  sign-off. The few that are keyboard-only (Slider, Scrubber, NavigationMenu
  and others) are listed in `registry/test/components/ui/base_test.rb`.
- Any rendered string goes in `registry/config/locales/velvetkit.en.yml`
  under `ui.thing.*`, read with `t("ui.thing.the_key", default: "…")` —
  never hardcoded, so a consumer app can translate it.
- Tests at `registry/test/components/ui/thing_test.rb`
  (`ViewComponent::TestCase` + Capybara; every test file starts with the
  `def setup_fixtures(*); end` / `def teardown_fixtures(*); end` boilerplate
  the others have).
- A Lookbook preview at
  `registry/test/components/previews/ui/thing_preview.rb` — this **is** the
  component's documentation; there's no separate hand-written guide page for
  an individual component (the few pages under `site/app/views/docs/` are
  broader topic guides, not per-component docs).

## Releases and CHANGELOG.md

The docs site's release notes (`/docs/releases`) are read from
`CHANGELOG.md`, which `bundle exec rake "changelog:release[X.Y.Z]"` writes
from git: new components with their `components.yml` description, and a line
per merged PR that changes `registry/app`, `registry/config` or `lib`, in the
PR's title. So:

- Title a PR `Component: what changed` on a `feat/` or `fix/` branch; `docs/`,
  `chore/`, `ci/`, `test/` and `style/` PRs are left out.
- Write under `## Unreleased` only what a title can't say, like an
  `Upgrading an app:` note; end a line about a PR with `(#N)` to use it in
  place of the title.
- To release, run the task, edit what reads badly, merge it as
  `docs(changelog): X.Y.Z`, then push the tag.

## Icons

Components name icons in Lucide's names. `registry/icons.yml` maps every icon
the components and previews draw to its name in each other library, and
`registry/icons/<library>/` holds the SVGs. Using a new icon in a component or
preview means adding it to `icons.yml` and running `bundle exec rake
icons:sync`; `test/velvetkit/icons_test.rb` fails until you do.

`velvetkit:add` renames icons with the patterns in `lib/velvetkit/icons.rb`, so
write icon names the ways it recognises: `Icon.new(name: "x")`,
`with_*_icon(name: :x)`, `icon: "x"` / `*_icon: "x"`, an `ICONS = { … }` map,
and in tests `svg[data-icon='x']` (not `assert_equal "x", el["data-icon"]`).
`rake test:namespaced` installs with Phosphor, so a name it misses fails there.

## Before opening a PR

```
bundle exec rubocop
bundle exec rake test     # gem + component tests + a namespaced-rewrite run
```

If the PR adds or changes a component or a docs page, commit it, then run
`bin/rails seo:lastmod` from `site/` and commit `site/config/lastmod.yml`. That
file holds the sitemap's `<lastmod>` dates, worked out from git history. The
build can't work them out itself, because the Docker context leaves out `.git`.
The site's SEO test fails when a page has no date.

A PR doesn't edit `CHANGELOG.md`, except for an `Upgrading an app:` note when
an app has to do something to get the change (re-run `velvetkit:add`, copy new
tokens or keyframes from `velvetkit.css`, add a package). See "Releases and
CHANGELOG.md".

`rake test` also regenerates every component under a different namespace
(`Kit::` instead of `UI::`) into `tmp/namespaced` and runs its tests there —
this is what proves the namespace rewrite (`Velvetkit::Namespace`) leaves
nothing pointing at the canonical `UI::`. If you add a component that
references another by its literal `UI::` name outside of normal rendering,
this is the run that catches it.

CI (`.github/workflows/ci.yml`) runs rubocop, `bundle-audit` (on both the gem
and `site/`), Brakeman (`site/` only — the gem itself has no controllers or
views), and the test matrix above on Ruby 3.3, 3.4 and 4.0. A `site` job copies
the kit into the docs app, type-checks the Stimulus controllers (`bun run
typecheck`, as Bun builds TypeScript without checking it) and runs the site's
`bin/rails test`.

Not every change runs all of it. `.github/scripts/changed-checks.sh` reads the
files a pull request changes and skips what they can't affect, so a pull
request that only edits `CHANGELOG.md` and `site/config/lastmod.yml` runs the
changelog's tests on Ruby 3.4 and the `site` job, and skips rubocop, the
audits and the rest of the tests. The required checks (`lint`, `scan_ruby`,
`test (3.3)`, `(3.4)`, `(4.0)`) still report, as passing: a skipped job counts
as one, and the test matrix is skipped step by step because a skipped matrix
job would be reported under another name. A push to `main`, and any change
under `.github/`, runs everything. If you add something CI should check, add
its path to that script and a case to `test/velvetkit/ci_changes_test.rb`.
