package biscuit

import (
	"testing"
	"time"

	"github.com/dyokto/whosent/internal/formats/biscuit/datalog"
	"github.com/dyokto/whosent/pkg/chain"
)

// The other forms the reference lists for the two P-256 samples, from
// samples/current/samples.json at eclipse-biscuit/biscuit b0f8521, where
// each ECDSA signature's (r, n-s) twin was added to revocation_ids.
var referenceOtherForms = map[string][]string{
	"test036_secp256r1.bc":             {"", "3045022100b60674854a12814cc36c8aab9600c1d9f9d3160e2334b72c0feede5a56213ea502205b0b440c23cc4cf7d9850c6031899edfa5094496887acbe1492f4583b671bdf2"},
	"test037_secp256r1_third_party.bc": {"", "30440220793f95665d9af646339503a073670ea2c352459d2a2c2e14c57565f6c7eaf6bc02203335203b81b98aa1ad44fab12df928cc6c7f724fb17df7f0c1de89dfbd2f5082"},
}

func TestOtherFormMatchesTheReference(t *testing.T) {
	for name, want := range referenceOtherForms {
		tok := readSample(t, name)
		for i, sb := range tok.Blocks {
			got := ""
			if alt := otherForm(sb.Signature); alt != nil {
				got = hexID(alt)
				if back := otherForm(alt); hexID(back) != hexID(sb.Signature) {
					t.Errorf("%s block %d: the other form of the other form is not the signature", name, i)
				}
			}
			if got != want[i] {
				t.Errorf("%s block %d: other form\n got %q\nwant %q", name, i, got, want[i])
			}
		}
	}
}

func TestEverySampleSignatureHasTheOtherFormOnlyIfECDSA(t *testing.T) {
	sf := loadSamples(t)
	for _, tc := range sf.Testcases {
		tok := readSample(t, tc.Filename)
		for i, sb := range tok.Blocks {
			if got := otherForm(sb.Signature) != nil; got != validDER(sb.Signature) {
				t.Errorf("%s block %d: other form %v, DER %v", tc.Filename, i, got, validDER(sb.Signature))
			}
		}
	}
}

func TestTheOtherSignatureFormIsRevokedToo(t *testing.T) {
	sf := loadSamples(t)
	root := sampleRoot(t, sf)
	tok := readSample(t, "test036_secp256r1.bc")
	alt := referenceOtherForms["test036_secp256r1.bc"][1]
	a := analyze(tok, Options{RootKeys: []Key{root}, Limits: datalog.DefaultLimits, Revoked: map[string]bool{alt: true}}, time.Unix(0, 0), nil)
	if a.blocks[0].revoked {
		t.Error("block 0 is revoked, but only block 1's other form is on the list")
	}
	if !a.blocks[1].revoked || a.blocks[1].status(RuleRevocation) != chain.StatusFail {
		t.Errorf("block 1's other form is on the list: revoked %v, B8 %v", a.blocks[1].revoked, a.blocks[1].status(RuleRevocation))
	}
}
