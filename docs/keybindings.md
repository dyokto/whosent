# Keybindings

Keys in the interactive view (`whosent FILE` or `whosent demo`). `?` shows them in the view too.

| Key | Action |
| :---: | :--- |
| `←/h` `→/l` | select a link (an arrow on the rail) |
| `↑/k` `↓/j` | select a row of authority |
| `J` `K` `pgup` `pgdn` | scroll the link panel |
| `tab` | switch panel, when they do not fit side by side |
| `r` | the raw link: header, claims or Datalog, digests |
| `space` | replay authority flowing down the chain |
| `t` | time mode: a timeline of every link, and `←` `→` move the clock |
| `[` `]` `shift+←` `shift+→` | move the clock in big steps |
| `0` | back to the time the chain was opened at |
| `x` | simulate revoking the selected link; again to undo (Biscuit and UCAN) |
| `X` | clear every simulated revocation |
| `a` | ask whether the chain would permit a request |
| `n` `p` | next or previous scenario, in the demo tour |
| `?` | help |
| `q` `esc` | quit, back |

Time mode shows what `check --at` would report. A simulated revocation is labelled as one and never reaches `check` or `ask`. `NO_COLOR`, `--ascii` (or `WHOSENT_ASCII=1`) and `--no-motion` are respected.
