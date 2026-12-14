# Verifying releases

Releases include Sigstore-signed checksums, a CycloneDX SBOM and SLSA build provenance.

The repository moved from `kanywst/whosent` to `dyokto/whosent` after v0.6.1, so the signing identity depends on the release:

| Releases | Repository | Certificate identity |
| --- | --- | --- |
| after v0.6.1 | `dyokto/whosent` | `https://github.com/dyokto/whosent/.github/workflows/release.yml@refs/tags/<tag>` |
| up to v0.6.1 | `kanywst/whosent` | `https://github.com/kanywst/whosent/.github/workflows/release.yml@refs/tags/<tag>` |

```bash
gh attestation verify whosent-<version>-<os>-<arch>.tar.gz -R dyokto/whosent
```

```bash
TAG=v<version>
gh release download "$TAG" -R dyokto/whosent -p '*-checksums.txt*'

cosign verify-blob \
  --bundle "whosent-${TAG#v}-checksums.txt.sigstore.json" \
  --certificate-identity "https://github.com/dyokto/whosent/.github/workflows/release.yml@refs/tags/${TAG}" \
  --certificate-oidc-issuer 'https://token.actions.githubusercontent.com' \
  "whosent-${TAG#v}-checksums.txt"

sha256sum -c "whosent-${TAG#v}-checksums.txt" --ignore-missing
```

For v0.6.1 and earlier, use `--certificate-identity "https://github.com/kanywst/whosent/.github/workflows/release.yml@refs/tags/${TAG}"` with `cosign verify-blob`. Their provenance was recorded under the `kanywst` account before the move, and `gh attestation verify -R kanywst/whosent` no longer finds it (HTTP 404, checked on v0.6.1); select it by owner instead:

```bash
gh attestation verify whosent-<version>-<os>-<arch>.tar.gz --owner kanywst
```
