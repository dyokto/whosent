# shellcheck shell=bash
# Sourced, hidden, at the start of demo/demo.tape: builds whosent into a
# throwaway directory and puts it first on PATH. The demo scenarios are minted
# in memory from fixed seeds, and --fixed pins their clock, so every render
# is the same. Nothing leaves the machine.
# Build output goes to build.log: on a cold module cache "go: downloading"
# lines would scroll the SETUP_OK marker out of what the tape waits on.
demo_dir=$(mktemp -d "${TMPDIR:-/tmp}/whosent-demo.XXXXXX")
go build -o "$demo_dir/whosent" ./cmd/whosent >>"$demo_dir/build.log" 2>&1 || { tail -20 "$demo_dir/build.log"; return 1; }
export PATH="$demo_dir:$PATH"
export PS1='\[\e[38;2;255;91;20m\]$\[\e[0m\] '
demo_cleanup() { rm -rf "$demo_dir"; }
