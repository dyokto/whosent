# Quick start

Check two JWT token exchange chains with `whosent check`: one where an agent gained a scope it was never given, then the same three exchanges done right. Then ask the valid chain about one request, and open a chain in the interactive view. whosent writes the example tokens and keys itself, so you need no identity provider and no network.

## Install

<!-- tabs -->

### Homebrew

macOS, prebuilt binary.

```sh
brew install --cask kanywst/tap/whosent
```

### Go

Needs Go 1.27.4 or later (the `go` line in `go.mod`). The latest release, v0.6.1, still declares the module path from before the repository moved, so `go install` needs that path and the version. Releases after v0.6.1 install from `github.com/dyokto/whosent/cmd/whosent@latest`, as the README shows. Installs to `$(go env GOPATH)/bin`.

```sh
go install github.com/kanywst/whosent/cmd/whosent@v0.6.1
```

### Linux and macOS binary

Pick the archive for your platform from the [releases page](https://github.com/dyokto/whosent/releases): `darwin-amd64`, `darwin-arm64`, `linux-amd64` or `linux-arm64`. The archive also carries shell completions and a man page.

```sh
gh release download -R dyokto/whosent -p 'whosent-*-linux-amd64.tar.gz'
tar xzf whosent-*-linux-amd64.tar.gz whosent
sudo install whosent /usr/local/bin/
```

### Debian and Ubuntu

```sh
gh release download -R dyokto/whosent -p 'whosent_*_linux_amd64.deb'
sudo apt install ./whosent_*_linux_amd64.deb
```

### Fedora and RHEL

```sh
gh release download -R dyokto/whosent -p 'whosent_*_linux_amd64.rpm'
sudo dnf install ./whosent_*_linux_amd64.rpm
```

### Windows (Scoop)

```sh
scoop bucket add kanywst https://github.com/kanywst/scoop-bucket
scoop install kanywst/whosent
```

<!-- /tabs -->

Check it is on your `PATH`:

```console
$ whosent version
whosent 0.6.1 ([..]) built [..]
```

## A chain where trust breaks

`whosent demo --emit DIR SCENARIO` writes one of the demo chains out as files: the tokens, the issuer's keys, and a trust file that maps the issuer to them. `jwt-bundle-widened` is three exchanged tokens, oldest first. alice signs in to `chat-ui`, which exchanges her token for `planner-agent`, which exchanges it again for `research-agent`.

```console
$ whosent demo --emit fixtures/widened jwt-bundle-widened
wrote jwt-bundle-widened to fixtures/widened
check it with:
  cd fixtures/widened && whosent check tokens.json --format jwt --trust trust.json --audience https://api.acme.example --at 2026-09-12T08:01:00Z
$ cd fixtures/widened
```

`check` prints the diagnosis without the interactive view. `--at` pins the time to when the example tokens are valid.

<!-- test: exit=1 -->
```console
$ whosent check tokens.json --trust trust.json --audience https://api.acme.example --at 2026-09-12T08:01:00Z
=== tokens.json · 3 links · JWT · issuer https://acme.okta.example, access token (RFC 9068)
    at 2026-09-12T08:01:00Z, skew 30s, audience https://api.acme.example

❌ INVALID: the chain breaks at link 2, and no authority reaches below it

  #  issuer → subject                   J1 J2 J3 J4 J5 J6 J7 J8 J9 J10 J11 J12
  0  alice@acme.example → chat-ui        ✓  ✓  ✓  ·  ✓  ·  ·  ·  ·   ·   ·   ·
  1  chat-ui → planner-agent             ✓  ✓  ✓  ·  ✓  ✓  ✓  ✓  ✓   ✓   ·   ·
  2  planner-agent → research-agent      ✓  ✓  ✓  ✓  ✓  ✓  ✓  ✗  ✓   ✓   ·   ·
     ✓ pass  ✗ fail  ! could not evaluate  ? not checked  - skipped  · does not apply

Findings
  ✗ J8 link 2: adds files:write, which token 1 did not hold [whosent bundle rule, derived from RFC 8693; not a procedure any specification defines (section 4.2, scope)]
...
  1 → 2  planner-agent → research-agent
      + exchanged: research-agent now acts for alice@acme.example
      = scope files:read
      - scope calendar:read dropped
      ✗ scope files:write was not in the token exchanged
...
```

Every token is signed by the issuer, so the signatures (J2) hold. The break is between exchanges: the last token carries `files:write`, which `planner-agent` dropped one hop earlier, so `research-agent` holds a scope nobody delegated to it. The exit status is `1` (INVALID).

## The same exchanges, done right

`jwt-bundle-healthy` is the same three hops, where each exchange only narrows the scope:

```console
$ cd ../..
$ whosent demo --emit fixtures/healthy jwt-bundle-healthy
...
$ cd fixtures/healthy
$ whosent check tokens.json --trust trust.json --audience https://api.acme.example --at 2026-09-12T08:01:00Z
...
✅ VALID: every rule checked for every link, and the chain holds
...
  2  planner-agent → research-agent      ✓  ✓  ✓  ✓  ✓  ✓  ✓  ✓  ✓   ✓   ·   ·
...
```

The exit status is `0`. A chain where nothing failed but some rule could not be checked, for example because no keys were given, exits `2` (INCOMPLETE), never `0`.

## Ask about one request

`ask` traces one request through the chain, link by link. `research-agent` cannot write files, because `planner-agent` dropped that scope:

<!-- test: exit=1 -->
```console
$ whosent ask tokens.json --trust trust.json --audience https://api.acme.example --at 2026-09-12T08:01:00Z --scope files:write
DENIED (AUTHORITATIVE): not held: the token presented last does not hold files:write

  link by link
  0  chat-ui                      holds
  1  planner-agent                lacks  token 1 does not hold files:write
  2  research-agent               lacks  token 2 does not hold files:write
```

It can read them:

```console
$ whosent ask tokens.json --trust trust.json --audience https://api.acme.example --at 2026-09-12T08:01:00Z --scope files:read
PERMITTED (AUTHORITATIVE): the token presented last holds it, and every rule was checked
...
```

`AUTHORITATIVE` means the chain verified with every input. Without `--trust` the answer would be `CONDITIONAL`, and `ask` exits `0` only for a valid chain that permits the request.

## Open it in the view

The same arguments without `check` open the interactive view. `←` and `→` select a link, `r` shows the raw token, `t` moves the clock, `a` asks about a request, and `q` quits. `whosent demo` opens a tour of every example chain in every format.

```sh
whosent tokens.json --trust trust.json --audience https://api.acme.example --at 2026-09-12T08:01:00Z
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../demo/demo-dark.gif">
  <img alt="The whosent view on an example chain" src="../demo/demo-light.gif" width="800">
</picture>

## Verify a release

Each release has a checksums file signed keylessly with cosign, a CycloneDX SBOM per archive, and SLSA build provenance. Releases up to v0.6.1 were built in `kanywst/whosent` and later ones in `dyokto/whosent`; the cosign identity pattern below accepts both. The provenance of v0.6.1 and earlier is found with `--owner kanywst`; for later releases use `-R dyokto/whosent`.

<!-- test: skip -->
```console
$ gh release download v0.6.1 -R dyokto/whosent \
    -p 'whosent-0.6.1-checksums.txt*' -p 'whosent-0.6.1-linux-amd64.tar.gz'
$ cosign verify-blob \
    --bundle whosent-0.6.1-checksums.txt.sigstore.json \
    --certificate-identity-regexp '^https://github.com/(dyokto|kanywst)/whosent/\.github/workflows/release\.yml@refs/tags/v' \
    --certificate-oidc-issuer https://token.actions.githubusercontent.com \
    whosent-0.6.1-checksums.txt
Verified OK
$ sha256sum --ignore-missing -c whosent-0.6.1-checksums.txt
whosent-0.6.1-linux-amd64.tar.gz: OK
$ gh attestation verify whosent-0.6.1-linux-amd64.tar.gz --owner kanywst
```

## Next

- [Formats](formats.md): what whosent reads in each format, and what it can and cannot vouch for
- [Inputs](inputs.md): every flag that supplies keys, facts, revocation lists and time, and the trust file
- [Checking from a script](../README.md#checking-from-a-script): `--json`, `--strict` and every exit status
- [Keybindings](keybindings.md): every key in the interactive view
