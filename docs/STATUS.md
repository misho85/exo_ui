# Status

Newest first. Dated state of the repository: what was measured and where the evidence is.
Rules live in the guides and in `.woodpecker/`, not here.

## 2026-12-23 — plug 1.21.0 (KRF-1057)

- EEF-CVE-2026-155471: `Plug.Upload` left its temporary files readable by every user of the
  machine. 1.20.6 → 1.21.0.
- Both lock files. The storybook's endpoint names its body limits (1 MB each).

## 2026-12-01 — Second dependency wave, makeup_html 1.0 by override (EXO-5, KRF-923)

- `mix.lock`: phoenix_live_view 1.2.14 → 1.2.15, ex_doc 0.40.4 → 0.40.5.
  `storybook/mix.lock`: phoenix_live_view 1.2.15, mdex 0.14.7 → 0.15.0 and mdex_native
  0.3.2 → 0.3.5 (mdex 0.14.7 carries EEF-CVE-2026-135775, so `main`'s storybook
  `mix hex.audit` is red until this lands), makeup_html 0.2.0 → 1.0.0.
- makeup_html goes in with `override: true` in `storybook/mix.exs`: phoenix_storybook 1.5.0,
  its latest release, still pins `~> 0.2.0`. It calls only `HTMLLexer.lex/1` and
  `Makeup.Registry.register_lexer/2`, which 1.0 keeps, and makeup_eex 2.0.2 accepts `~> 1.0`.
  Measured on the NUC with the same script against both versions: the storybook source
  render (`CodeRenderer.render_source/1`) gives the identical token set; the HTML lexer
  under 1.0 gives the same tags, attributes and strings and two finer tokens: a comment is
  `cm` instead of `c`, and `&amp;` is its own `ni` (entity) instead of part of the text.
  Drop the override once phoenix_storybook allows 1.0.
- Proof on the NUC (`test-nuc --korak test`, no full suite and no visual regression run, by
  the owner's order): the step's own `mix hex.audit` in both projects (clean), `mix format
  --check-formatted`, `mix compile --warnings-as-errors`, `deps.unlock --check-unused` in
  both, storybook `assets.build` + `compile --warnings-as-errors`, storybook tests
  `asset_watcher_test`, `release_distribution_test`, `not_found_test`: 17 tests, 0 failures.

## 2026-11-20 — phoenix 1.8.17, phoenix_live_view 1.2.14 in both locks (EXO-4, KRF-822)

- `mix.lock` and `storybook/mix.lock`: `phoenix` 1.8.16 → 1.8.17 (CVE-2026-129344: an
  unserialisable channel message takes down every client on a shared topic;
  CVE-2026-128361: an unsanitised presence key crashes the Presence tracker);
  `phoenix_live_view` 1.2.13 → 1.2.14 (EEF-CVE-2026-126334: a LiveView join without
  `"url"` skips the `live_session` `on_mount` hooks).
- Evidence (NUC, `test-nuc --korak test`): `mix hex.audit` clean in both projects; `mix
  test` 673 tests, 1 failure — `TrackedIgnoredFilesTest` (test-nuc exports are not git
  checkouts, so the `git ls-files` tests fail there); storybook `mix test` 17/17 and `bun
  run test:browser` green.
- PR #66 pipeline 45: `mix test` 673/0, storybook 17/0, Playwright 127 passed; only
  `visual:check` red — `overlays/drawer` 72 % over its baseline. The same commit on the NUC
  passed the drawer and flagged `recipes/import_export_workflow` (10.4 %) and
  `recipes/release_readiness_workflow` (1.5 %) instead; PR pipeline 39 failed it on two other
  stories. A diff that moves between stories from run to run is capture timing, not this
  change (the 1.2.14 changelog touches no transition or overlay code). main cannot be
  compared today: its own `mix hex.audit` now fails on EEF-CVE-2026-126334.
- **Merged and deployed 2026-11-20** (merge `49ad6a2`). Storybook rollback image
  `app-quantify-virtual-application-o7gkl9:pre-phx1817` = `55f4b2b20f97`, tagged before the
  merge; new image `78e5bb332c47` live 21:39 UTC with `phoenix-1.8.17`,
  `phoenix_live_view-1.2.14`. Probe: `exo-ui.krafter.dev` 302 to `/welcome` as before; the
  `/live` socket answers a heartbeat; in Chrome the Drawer story
  (`/components/overlays/drawer`) connects its LiveView with no console errors. The only
  error line since boot is the usual `inotify-tools` notice of the dev live-reloader.

## 2026-11-18 — Every dependency on its latest release (EXO-3, KRF-821)

- **Hex** (`mix deps.update --all` in both projects): phoenix_live_view 1.2.12 → 1.2.13,
  websock_adapter 0.7.2, ex_doc 0.40.4, floki 0.38.5, makeup 1.2.3, makeup_erlang 1.1.0;
  storybook: bandit 1.15.0, phoenix_live_reload 1.7.0, mdex 0.14.7, mdex_native 0.3.2,
  esbuild 0.10.1, nimble_options 1.2.0, rustler_precompiled 0.10.1. The only row
  `mix hex.outdated` still shows is **makeup_html 0.2.0 (1.0.0 exists)**: phoenix_storybook
  1.5.0, its latest release, requires `~> 0.2.0`.
- **esbuild binary** (storybook `config :esbuild`) 0.24.2 → 0.28.2.
- **npm:** @playwright/test 1.59.1 → 1.65.1 (Chromium 159), lightningcss-cli 1.32.0 → 1.33.0,
  pixelmatch 7.2.0 → 8.0.0 (color metric YIQ → OKLab HyAB, `threshold` 0.1 kept).
- **Visual baselines stay as they were.** On ci-linux01 through test-nuc, two screenshots
  (`data_display/resource_list`, `navigation/wizard_sidebar`) came out 1.0 % and 0.8 % off:
  the component renders were identical, only the story's source sample listed the same
  attributes in another order. The same commit with those two re-taken then failed Woodpecker
  by exactly the same amounts the other way round. phoenix_storybook writes the sample from
  the attribute map, and since OTP 26 a small map orders atom keys by atom index (creation
  order), not by name, so the order follows the build, not the code. Woodpecker gets the
  committed order; a fresh test-nuc build may not — compare those two pages by eye before
  re-taking them. The diff was 0.96 % and 0.74 % under pixelmatch 7 on the same run, so the
  new metric did not cause it.
- **Measured** on ci-linux01 (test-nuc, CI step `test`): `mix hex.audit` clean in both
  projects, `check:css`, format, `compile --warnings-as-errors`, root `mix test` 673 tests,
  1 failure — `TrackedIgnoredFilesTest`, which needs a git repository the export lacks (as
  in EXO-2); storybook `mix test` 17/0; `test:browser` 127 passed; capture 119/119 (two
  flaky captures in the first run — context menu click timeout, live_reload socket — both
  passed on the next two runs), `capture:validate` ok, `visual:check` red only on the two
  source-sample pages above.

## 2026-11-18 — plug 1.20.4 (EEF-CVE-2026-120287), telemetry 1.4.3 in both locks (EXO-2)

- `mix.lock` and `storybook/mix.lock`: plug 1.20.3 → 1.20.4 (EEF-CVE-2026-120287, published
  2026-11-17, plug < 1.20.4) and telemetry 1.4.2 → 1.4.3, the latest stable releases on hex.pm.
  `mix deps.update plug telemetry` in each project; nothing else moved.
- **Measured** on ci-linux01 (test-nuc, CI step `test`): `mix hex.audit` clean in both projects;
  `mix format --check-formatted`, `mix compile --warnings-as-errors`; root `mix test` 673 tests,
  1 failure — `TrackedIgnoredFilesTest`, which runs `git ls-files` and a `git archive` export has no
  repository; storybook `mix compile --warnings-as-errors` + `mix test` 17 tests, 0 failures.

## 2026-11-09 — The deep audit prompt follows the fleet standard (EXO-1)

- **`docs/prompts/exo-ui-project-audit.md` is v2.** It says WHAT is audited here; HOW a round
  runs and what it leaves behind is the fleet standard "Deep audit — krug na platformi"
  (Pogon › Tehnički standardi, mirrored in `krafter-infra/standards/tehnicki-standardi/deep-audit.md`).
  A round now ends as a Pogon project `ExoUI deep audit <date>` in team `EXO`, with its documents
  mirrored to `docs/audit/<krug>/` and closed when its LEDGER plan ships.
- **Removed from the prompt** because the standard owns them: output location and templates,
  finding format, severity, orchestration phases, final answer. The v1 output in
  `docs/audits/2026-04-28/` and the status in `docs/audits/2026-05-04/` stay where they are, as
  history before the platform.
- **Fixed in the prompt:** charts live in `lib/exo_ui/charts/`, stories in
  `storybook/stories/components/<group>/`; the missing reference audit
  `docs/audits/2026-04-24-exo-ui-project-analysis.md`, `mix credo` and `mix dialyzer` (no such
  deps) are gone; counts of files, tests and hooks became the commands that measure them.
- **Added:** dimension 00 (measures), 11 docs-truth, 12 house rules without a guard, 13
  regressions of the 2026-04-28 and 2026-05-04 rounds. No code changed.

## 2026-11-09 — CI back on, `main` green at `ac62821` (KRF-744)

- **Woodpecker repo 17 is active again.** It was switched off on 2026-10-29 together with
  the whole fleet, by the owner's decision to pause CI until launch (KRF-739). It was switched
  back on on 2026-11-07, when the GitHub webhook was re-created at 16:09 UTC. Pull requests
  get a pipeline again: #60 got pipeline 13. Merging still does not wait for CI.
- **Merged while CI was off:** #55–#59, with no pipeline at all.
- **The first runs after the return were red on an advisory, not on code.** The `advisories`
  cron failed in pipelines 11 and 12, on 2026-11-08 and 2026-11-09, at `2ae5d1b`. The cause
  was `phoenix_html` 4.3.0 (EEF-CVE-2026-117645) in `mix.lock` and `storybook/mix.lock`.
  `ci.yaml` runs the same `mix hex.audit` before ExUnit, so a full pipeline on that commit
  could not have judged any test.
- **Fix:** #60 bumps `phoenix_html` to 4.4.0 in both locks (merge `ac62821`).
- **Verdict on `ac62821`**, which is `2ae5d1b` plus those two lock lines:
  - push pipeline 14 is green in every step: `test` (ExUnit for the library and the storybook,
    browser suite, visual regression), `artifacts`, `release` and `notify`. That covers
    #55–#59.
  - The `advisories` cron, run by hand as pipeline 15, is green, and the Kuma monitor
    `exo_ui-advisories` reported `up`.
- **Storybook in production:** deployed at `ac62821`. It runs `phoenix_html-4.4.0`, and
  `/welcome` returns 200.
