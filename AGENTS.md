# AGENTS.md

Guidance for AI coding agents working in this repo. `CLAUDE.md` only imports
this file, so every agent reads the same instructions.

## Project

One inventory of everything that expires — TLS certs, intermediate
CAs, secrets, IAM keys, Vault leases, domains — **ranked by blast radius**, so the
cert on the payment path outranks the one on a staging dashboard. Go, `cmd/` +
`internal/{config,output,rank,source}`. Deliberately a merge of the former
`tls-expiry-radar` and `secret-rotation-calendar`: one tool, one code path.

## Project commands

What the shared verbs do in this repo, and the ones only it has. `make help`,
`make setup` and `make lint` are as described under `## Commands`.

```sh
make build          # Compile the binary into ./bin
make install        # Install the binary for the current user (PREFIX= for a system path)
make uninstall      # Remove the installed binary
make test           # Run the Go tests (race detector, coverage.out)
make tidy           # Tidy modules
make clean          # Remove build artifacts
make ext-build      # Package the VS Code extension into a .vsix
make ext-test       # Run both integrations' tests (needs `make build` first)
make ext-install    # Install the editor integrations for the current user
make ext-uninstall  # Remove the editor integrations
make ext-clean      # Remove the extensions' build output and node_modules
make run            # Run the binary
make format         # Rewrite the sources to canonical form — Go and TypeScript
make analyze        # Lint with the house rule set
```

The `ext-*` verbs are separate from the Go ones on purpose: `extensions/` holds
two projects with their own toolchains (npm, plenary), so `make test` stays the
Go tests and `make clean` does not cost an `npm ci` to undo.

## Project conventions

- `CHANGELOG.md` and `version.txt` are written by release-please from the commit
  messages (`feat:`/`fix:` set the version bump). Don't edit either by hand: the
  `[Unreleased]` rule in the shared conventions does not apply here.

## Guardrails

- Prefer the standard library; a new module needs a reason.
- Ranking by blast radius is the product. A new source must supply the signals
  `internal/rank` needs, not just an expiry date.
- A source that talks to a cloud API needs its per-service collection behind a
  seam (`collectServices` in `internal/source/aws.go` is the pattern), so the
  rule that one denied permission must not lose the other services' findings is
  testable without an account. That rule is the one nobody could check before.
- Don't split this back into per-source tools.
- Don't touch generated files or lockfiles by hand.
- Ask before large refactors or destructive operations.

<!-- BEGIN MANAGED — do not edit below this line. -->
<!-- Synced from the shared config. The drift check diffs this region only;
     everything above it is yours. A local edit below this marker is drift and
     the next sync overwrites it. -->

## Commands

FC-GEN-057: the same eight verbs in every repo, so `make test` means the same
thing everywhere. FC-GEN-058: a verb this repo cannot support must **fail** —
`ci.yml` runs `make test`, and a stub that exits 0 is a green badge measuring
nothing. Wire it, or declare it under `## Not applicable` in README.md.

```sh
make help     # Show this help
make setup    # Install the pre-commit hook
make lint     # Run all pre-commit checks on the whole tree — the gate
make format   # Rewrite what the gate can fix
make install  # (wire this up)
make build    # (wire this up)
make run      # (wire this up)
make test     # (wire this up — ci.yml runs it)
make analyze  # (wire this up)
```

All eight verbs ship here (FC-GEN-057). The unwired ones fail with a message
saying so; wire them, or turn them into declared no-ops that exit 0 and print
why they do not apply, listed under "Not applicable" in the README
(FC-GEN-058).

## Tooling

Shared config — the GitHub workflows, `.pre-commit-config.yaml`,
`.editorconfig`, `.hadolint.yaml`, the managed region of `SECURITY.md` — is
managed centrally. Edit it there, not here; a local edit is drift and the next
sync overwrites it. A project's own security sections (a trust model, how to
verify a release) go below `SECURITY.md`'s `END MANAGED` marker, where the sync
never reaches.

- `make setup` installs the pre-commit hook, and that is the whole of it.
  Don't add a `.githooks/` directory: `core.hooksPath` replaces `.git/hooks/`
  wholesale, so setting it silently stops every pre-commit hook from running.
- Hooks are pinned by commit SHA with the tag in a trailing comment. A tag can
  be moved, a SHA cannot.
- **`make lint` is the gate, and it must stay the whole gate.** It runs
  `pre-commit run --all-files`, nothing narrower. `ruff check .` here while
  `.pre-commit-config.yaml` also pins `ruff-format` means the target stops
  predicting CI, which is its only job.
- **The `quality` job is a checkout plus `pre-commit/action`.** `actionlint`,
  `editorconfig-checker` and `typos` used to run there as CI-only steps ahead of
  pre-commit, fail-fast — so nothing local reproduced them and a typo meant the
  hooks never ran at all. All three are pre-commit hooks now. Add a step to the
  workflow only for something that genuinely has no hook.
- **`_typos.toml` is where a false positive gets recorded**, with a comment
  explaining why the word is real — never `extend-exclude` on a whole file.
  `typos` reads a release-please CHANGELOG link label (`[e93ba88]`) as prose,
  and rejects real words like `noet` (the vim modeline) and `enew` (Neovim's
  empty buffer).
- **Tool versions are pinned here, and your host's may differ.** If a check
  passes locally and fails in CI, suspect version skew first and reproduce with
  the pinned one (`uvx ruff@<pinned rev>`).
- **Dependabot is the only bot watching dependencies.** Renovate was removed:
  both watched `github-actions`, which meant two pull requests per bump, one
  auto-merged and one going stale. Dependabot *alerts* are a separate product
  and stay on, managed by `apply-settings.sh`.

## Conventions

- Match existing style; don't reformat unrelated code.
- Conventional Commits for messages (see CONTRIBUTING.md).
- Update CHANGELOG.md (`## [Unreleased]`), docs/, and examples/ with behavior changes.
- Never commit secrets; CI runs gitleaks. Keep `.env` out of git.
- 120 columns, enforced by `.editorconfig` and `editorconfig-checker`. Markdown
  is exempt: prose reflows, a table row does not.

## Landing page (`docs/index.html`)

Every shipping repo carries one: a single self-contained page served by GitHub
Pages next to the mkdocs build. `docs/index.html` in the skeleton is the
template — the fill-in order, the accent palette per cluster, and the rules are
in the comment at the top of that file. The parts that are not style
preferences:

- **`site_description` in `mkdocs.yml` is the tagline.** Reuse it verbatim so
  the landing page, the docs site and the GitHub description cannot drift.
- **The description comes from the README preamble** — the paragraphs before the
  first `##`. Lifting from further down is how a pasted terminal table ends up
  as the page description.
- **Accent colour comes from the cluster** (platform blue, security orange-red,
  CLI cyan-indigo, GreenOps green), not from taste. A project takes its own
  colour only when the colour means something.
- **No external requests** — no CDN, no font, no analytics.
- **Claim only what the repo backs.** If the image is not published yet, show
  the local `make build`, not a `docker pull` that 404s.

Skip it entirely for repos with no implementation: a landing page with an
install command for code that does not exist is the worst kind of claim.

<!-- END MANAGED -->
