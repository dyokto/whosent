// Project-specific settings for the docs site. The rest of website/ is the shared
// template from dyokto/.github docs-site/; see site.config.example.mjs there.
export default {
  owner: 'dyokto',
  name: 'whosent',
  license: 'Apache-2.0',
  description:
    'A TUI and checker for delegation chains: JWT token exchange, Biscuit, UCAN and macaroons, showing where trust breaks.',
  tagline: ['Who sent this agent?', 'whosent follows the chain.'],
  pitch:
    'Open a JWT token exchange chain (RFC 8693 act), a Biscuit, a UCAN delegation chain or a macaroon. whosent shows the human at the root, how authority narrows hop by hop, and the link where the chain breaks, with the rule that failed. whosent check prints the same diagnosis for scripts, with an exit status per verdict.',
  facts: ['Go', 'one static binary', 'TUI and CLI', 'Apache-2.0'],
  status: {
    label: 'Pre-1.0 (v0.6.1).',
    text: 'Flags, rules and output may change before 1.0.',
  },
  primaryDoc: { slug: 'formats', label: 'Formats' },
  verify:
    'Each release has a cosign-signed checksums file, a CycloneDX SBOM per archive and SLSA build provenance.',
  failClosed:
    'A rule whose input is missing is reported as not checked, never as passing. A chain with an unchecked rule is INCOMPLETE and exits 2, not 0.',
  pages: [
    { src: 'docs/quickstart.md', slug: 'quickstart' },
    { src: 'README.md', slug: 'overview', title: 'Overview' },
    { src: 'docs/formats.md', slug: 'formats', group: 'Guides' },
    { src: 'docs/inputs.md', slug: 'inputs', group: 'Guides' },
    { src: 'docs/keybindings.md', slug: 'keybindings', group: 'Guides' },
    { src: 'docs/verifying-releases.md', slug: 'verifying-releases', group: 'Guides' },
    { src: 'docs/adapters.md', slug: 'adapters', title: 'Writing a format adapter', group: 'Contributing' },
    { src: 'SECURITY.md', slug: 'security', title: 'Security policy', group: 'Project' },
    { src: 'CONTRIBUTING.md', slug: 'contributing', title: 'Contributing', group: 'Project' },
    { src: 'RELEASING.md', slug: 'releasing', title: 'Releasing', group: 'Project' },
  ],
  collapsed: ['Contributing'],
  quickstart: {
    setup: 'rm -rf fixtures/widened fixtures/healthy && CGO_ENABLED=0 go build -o bin/ ./cmd/whosent',
    path: ['bin'],
    replace: [[/\bv?\d+\.\d+\.\d+\S*/g, 'VERSION']],
  },
};
