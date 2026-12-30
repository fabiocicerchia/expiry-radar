# expiry-radar

[![CI](https://github.com/fabiocicerchia/expiry-radar/actions/workflows/code-quality.yml/badge.svg)](https://github.com/fabiocicerchia/expiry-radar/actions/workflows/code-quality.yml)
[![Security](https://github.com/fabiocicerchia/expiry-radar/actions/workflows/security.yml/badge.svg)](https://github.com/fabiocicerchia/expiry-radar/actions/workflows/security.yml)
[![License](https://img.shields.io/badge/license-Apache_2.0-blue.svg)](LICENSE)
[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/fabiocicerchia/expiry-radar/badge)](https://securityscorecards.dev/viewer/?uri=github.com/fabiocicerchia/expiry-radar)
[![CI carbon](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/fabiocicerchia/expiry-radar/gh-pages/badge.json)](.github/workflows/carbon-badge.yml)

One inventory of everything that expires — TLS certs, intermediate CAs, secrets,
IAM keys, Vault leases, domains — ranked by blast radius, so the cert on the
payment path outranks the one on a staging dashboard.

Merge of the former `tls-expiry-radar` and `secret-rotation-calendar`: they are
one tool with one code path. Building two would just be two dormant repos.

**Ranking by blast radius is the entire value.** Any script can list expiry
dates; the value is ordering by consequence, inferred from traffic, ingress
class and namespace, and overridable.

## Features

- One inventory of everything that expires — TLS certificates, intermediate
  CAs, secrets, IAM keys, Vault leases, domains and cluster trust anchors —
  instead of one script per kind.
- Covers the ones nobody watches: admission webhook and aggregation-layer CA
  bundles, service mesh trust anchors, and whether cert-manager is actually
  renewing what it claims to.
- **Twenty-three sources**, one `Item` contract. No credential at all: TLS
  endpoints, RDAP domains, SAML/OIDC federation metadata. Clouds: AWS, Google
  Cloud, Azure, Scaleway, DigitalOcean, Hetzner, Kubernetes, Vault. Edge:
  Cloudflare, Fastly. Registrars: Namecheap, plus DNSimple, Gandi, Porkbun and
  GoDaddy behind one adapter. Identity: Okta, Entra ID. Forges and registries:
  GitLab, GitHub, Harbor, JFrog. Code signing: Apple. Plus a rotation-policy
  inventory for the keys that never expire, and whatever you record by hand.
  Full table, with the permission each one needs, in
  [`docs/sources.md`](docs/sources.md).
- **Knows the difference between a date and a deadline.** Where a provider says
  something else is already renewing — a managed certificate, a registrar's
  auto-renew, a healthy cert-manager `Certificate` — that row is de-ranked, so
  the ones nobody is renewing rise to the top on their own.
- **Ranked by blast radius**, inferred from traffic, ingress class and
  namespace, so the cert on the payment path outranks the one on a staging
  dashboard. Overridable where the inference is wrong.
- Most of the inventory is **discovered**: grant read access and the sources
  enumerate themselves.
- A `manual` source for what nothing can discover — a registrar with no RDAP,
  a hand-rotated credential, a code-signing cert on somebody's laptop — ranked
  by the same rules as everything else.
- Four output formats: text, `ical` for the renewals calendar, `prometheus`
  for alerting, and a standalone `html` report.
- `-fail-within N` turns it into a CI gate.
- Flags add to the config rather than replacing it, so a one-off probe needs
  no config file at all.
- **A failed source is never silent**: it returns what it managed to read,
  prints the failure to stderr, and exits 3 — because a report that quietly
  lost a source looks exactly like a clean estate.
- The same binary runs in the editor: a ranked panel, diagnostics on the
  config lines that declared what is about to break, and the HTML report in a
  tab.

## Install

macOS, via Homebrew:

```sh
brew install fabiocicerchia/tap/expiry-radar
```

Linux — a `.deb`, `.rpm`, `.apk` or Arch package from the
[latest release](https://github.com/fabiocicerchia/expiry-radar/releases/latest):

```sh
sudo dpkg -i expiry-radar_*_linux_amd64.deb     # or rpm -i / apk add --allow-untrusted
```

Or with Go:

```sh
go install github.com/fabiocicerchia/expiry-radar/cmd/expiry-radar@latest
```

Or from a checkout:

```sh
make build                    # -> ./bin/
make install                  # -> $GOBIN, or $GOPATH/bin
make install PREFIX=/usr/local  # -> /usr/local/bin
```

## Usage

```sh
make build
./bin/expiry-radar -endpoints shop.example.com -domains example.com
./bin/expiry-radar -config expiry-radar.json -format ical -out renewals.ics
./bin/expiry-radar -config expiry-radar.json -format prometheus
./bin/expiry-radar -config expiry-radar.json -format html -out report.html
./bin/expiry-radar -config expiry-radar.json -fail-within 14   # CI gate
./bin/expiry-radar -config expiry-radar.json -only cloudflare  # one source
```

Copy `expiry-radar.example.json` to `expiry-radar.json` to enable the
credentialed sources. Flags add to the config rather than replacing it, so a
one-off probe needs no config file at all.

Most of the inventory is **discovered** — grant read access and the sources
enumerate. `endpoints` and `domains` you **record**, and `manual` holds what
nothing can discover: a registrar with no RDAP, a credential rotated by hand, a
code-signing certificate on somebody's laptop. Manual items are ranked by the
same rules as everything else — see [`docs/sources.md`](docs/sources.md).

Exit codes: `0` clean · `1` a `-fail-within` threshold was breached · `2` bad
usage or config · `3` partial results, at least one source failed. A source that
fails still returns what it managed to read, and the failure is printed to
stderr — a report that quietly lost a source reads exactly like a clean estate.

## Editors

The same binary, in the editor: a ranked panel, diagnostics on the lines of
`expiry-radar.json` that declared what is about to break, and the full HTML
report in a tab.

```sh
code --install-extension fabiocicerchia.expiry-radar   # from the Marketplace
make ext-install                                       # or from this checkout
```

`make ext-install` packages and installs the VS Code extension and symlinks the
Neovim plugin onto your packpath, so `git pull` updates both. `make ext-uninstall`
removes them.

Neovim 0.11+ users get [`extensions/nvim`](extensions/nvim) — `:ExpiryRadarReport`,
`:ExpiryRadarList`, `:ExpiryRadarProbe`. Both live in [`extensions/`](extensions/)
and are documented in [`docs/editors.md`](docs/editors.md).

## Verify the download

Every release is signed with [cosign][cosign], keyless: the identity is the
workflow that published it, not a key anybody holds.

```sh
cosign verify-blob \
  --bundle checksums.txt.bundle \
  --certificate-identity-regexp 'https://github.com/fabiocicerchia/expiry-radar' \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  checksums.txt
sha256sum --ignore-missing -c checksums.txt
```

[cosign]: https://docs.sigstore.dev/

## Documentation

Full docs live in [`docs/`](docs/), starting with
[`docs/sources.md`](docs/sources.md) for what each source reads and the exact
permission it needs. Runnable examples live in [`examples/`](examples/):
[`basic/`](examples/basic/) needs no credentials at all,
[`multi-provider/`](examples/multi-provider/) wires up several providers and
names the environment variable each one needs.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Security issues go through
[GitHub Security Advisories](https://github.com/fabiocicerchia/expiry-radar/security/advisories/new),
never a public issue — see [SECURITY.md](SECURITY.md).

## License

Licensed under the Apache License, Version 2.0. See [LICENSE](LICENSE).
