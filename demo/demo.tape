# The README demo. Render with demo/render.sh (vhs v0.12.1); the theme and
# shared settings come from demo/style/. Set lines go first: vhs ignores a
# Set that comes after any other command.
Set Width 1280
Set Height 800
Require go

# Build out of sight. The marker is split with quotes so it only appears in
# the command's output, never in the typed line, or Wait would match the
# moment it was typed. A failed setup never prints it, so the render fails.
Hide
Type `source demo/setup.sh && echo "SETUP""_OK"`
Enter
Wait+Screen@300s /SETUP_OK/
Type "clear"
Enter
Sleep 300ms
Show

# A bundle of three exchanged JWTs: alice, then a chat UI, a planner and a
# research agent. The last exchange gained a scope, and the chain breaks
# there. --fixed mints at a fixed time, so every render is the same.
Type "whosent demo jwt-bundle-widened --fixed"
Sleep 400ms
Enter
Sleep 3s

# Walk back along the rail to the hop that held.
Left
Sleep 1s
Right
Sleep 1.2s

# Ask whether the last token may write files: the scope that appeared from
# nowhere. Selecting its row prefills the question.
Down
Sleep 700ms
Type "a"
Sleep 1.4s
Enter
Sleep 3s
Escape
Sleep 500ms
Type "q"
Wait
Sleep 300ms

# A UCAN chain, each hop signed. Simulate revoking the middle delegation:
# everything below it dies, nothing above.
Type "whosent demo ucan-healthy --fixed"
Sleep 400ms
Enter
Sleep 3s
Right
Sleep 600ms
Type "x"
Sleep 5s

# Quit out of sight, so the last frame is the revoked chain.
Hide
Type "q"
Wait
Type "demo_cleanup"
Enter
