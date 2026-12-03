# Inputs

The flags that supply what a rule needs to be checked: keys, an audience, authorizer facts, a revocation list, the evaluation time. A rule whose input is missing is reported as not checked, never as passing.

| Flag | For | What it supplies |
| :--- | :--- | :--- |
| `--jwks ISSUER=PATH` or `ISSUER=https://URL` | JWT | an issuer's key document; repeatable |
| `--trust FILE` | JWT | a file mapping issuers, and actors that sign actor proofs, to key documents (below) |
| `--root-key KEY` | Biscuit, Macaroon | Biscuit: a root public key (`ed25519/...`, `secp256r1/...`, or a file). Macaroon: the root key (hex, `text:SECRET`, or a file) |
| `--audience AUD` | JWT | the party the chain is presented to |
| `--fact FACT`, `--authorizer FILE` | Biscuit, Macaroon | authorizer facts and policies; for a macaroon, a satisfied predicate |
| `--revoked-jtis FILE` | Biscuit, UCAN | revoked ids, one per line: block revocation ids or delegation CIDs |
| `--at TIME` | all | evaluate at another time: RFC 3339, unix seconds, or `+25m` / `-1h` |
| `--skew DURATION` | all | clock skew tolerance, at most 5m (default 30s) |
| `--reverse` | JWT | the tokens were handed over newest first |

The trust file:

```json
{"issuers": {
  "https://idp.example.com": {"jwks_file": "jwks/idp.json"},
  "https://login.example.org": {"jwks_url": "https://login.example.org/.well-known/jwks.json"}
},
 "actors": [
  {"iss": "https://idp.example.com", "sub": "planner-agent", "jwks_file": "jwks/planner.json"}
]}
```

`actors` is optional. An actor is named by the pair (`act.iss`, `act.sub`), and its keys are the ones it signs actor proofs or Actor Chain step proofs with; they must come from somewhere other than the issuer, or the proofs cannot expose an issuer that invents an actor.
