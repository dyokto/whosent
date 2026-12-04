# Sourced, hidden, at the start of demo/demo.tape: builds whosent into a
# throwaway directory and puts it first on PATH. The demo scenarios are minted
# in memory from fixed seeds, and --fixed pins their clock, so every render
# is the same. Nothing leaves the machine.
demo_dir=$(mktemp -d "${TMPDIR:-/tmp}/whosent-demo.XXXXXX")
go build -o "$demo_dir/whosent" ./cmd/whosent || return 1
export PATH="$demo_dir:$PATH"
export PS1='\[\e[38;2;255;91;20m\]$\[\e[0m\] '
demo_cleanup() { rm -rf "$demo_dir"; }
