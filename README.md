# linux-ascii

Print Tux, the Linux mascot, in your terminal. One file, pure bash, no runtime
dependencies — and he waddles if you ask nicely.

```
$ Linux
     .-------.
    /  o   o  \
    |    ^    |
     \  ---  /
     .'     '.
   /           \
  |  ._______.  |
  |  |       |  |
  |  '-------'  |
   \           /
    '-._____.-'
      _|   |_
     (__) (__)
```

```
$ Linux -a
(tux rocks from foot to foot, waddles to the middle of the terminal,
 blinks twice, and stops)
```

Prefer the seven-line penguin that 1.0 shipped? `Linux --classic`.

## Installation

```sh
git clone https://github.com/Coke-Kyo7a/linux-ascii.git
cd linux-ascii
install -Dm755 Linux ~/.local/bin/Linux
```

Make sure `~/.local/bin` is on your `PATH`:

```sh
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc ;;
esac
```

System-wide:

```sh
sudo install -Dm755 Linux /usr/local/bin/Linux
```

Prefer a lowercase command? Drop a symlink:

```sh
ln -s ~/.local/bin/Linux ~/.local/bin/tux
```

## Usage

`Linux -h` prints exactly this:

```
Usage: Linux [OPTIONS]

Print Tux, the Linux mascot.

Options:
  -a, --animate        waddle to the middle of the terminal, then stop
  -l, --loop           keep waddling until interrupted (implies -a)
  -s, --speed SECS     seconds per animation frame (default 0.05)
  -c, --color          always colorize
  -p, --plain          never colorize
  -r, --rainbow        cycle colors while animating
      --classic        print the original 1.0 seven-line Tux
  -v, --version        print version
  -h, --help           print this help

Environment:
  NO_COLOR             if set, disables color (see no-color.org)
  COLUMNS, LINES       terminal size, used when stty/tput are unavailable

With -a and stdout not a terminal, the static penguin is printed instead.
```

Examples:

```sh
Linux                  # plain penguin, colorized when stdout is a terminal
Linux -p               # guaranteed plain ASCII, good for pipes and files
Linux -a               # waddle to the middle, blink, stop
Linux -l               # waddle forever, until you press Ctrl-C
Linux -a -s 0.03 -r    # fast, rainbow-colored waddle
Linux --classic        # the original seven-line Tux, no animation
Linux -p >> ~/.motd    # plain art in a login banner
```

## The animation

Tux is drawn from three parts — head, body, legs-and-feet — so they can move
independently. One waddle cycle is four frames:

| frame | body | feet | bob |
|-------|------|------|-----|
| 1 | leans left | swings right | down |
| 2 | centered | centered | up |
| 3 | leans right | swings left | down |
| 4 | centered | centered | up |

The body and the feet sway in opposite directions, and the bob lands on the
frames where both are planted. That phase relationship is what reads as
walking; sliding the whole sprite sideways just reads as shaking, which is
what the first attempt did. He blinks on a loose schedule rather than every
cycle, and after arriving he blinks twice before the screen is handed back.

## Behavior notes

- **Color** is on only when stdout is a terminal and `NO_COLOR` is unset
  (see [no-color.org](https://no-color.org)). `-c` / `-p` override it.
- **Animation** requires a terminal. Piped output falls back to the static
  penguin, so `Linux -a | tee file` never writes escape sequences into a file.
- **Terminal size** comes from `stty`, then `tput`, then `$COLUMNS`/`$LINES`,
  then 80×24. If the window is too short or narrow for the sprite, `-a`
  quietly prints the static version instead of a garbled half-penguin.
- **No tearing**: every frame is composed in memory and pushed with a single
  write, wrapped in the synchronized-update escape (`DEC 2026`) — terminals
  that support it never paint a half-drawn penguin, and terminals that do not
  ignore the sequence.
- **Clean exit**: the animation runs on the alternate screen, the cursor is
  always restored, and Ctrl-C is cleaned up via `trap`, including in `-l`.
- **Zero external commands** on the static path — no `cat`, no `echo`, just
  bash builtins and `printf`. Animation additionally needs `sleep`.

## Customizing

The art lives in the `ART` heredocs near the top of `Linux`:

```sh
mapfile -t HEAD <<'ART'
     .-------.
    /  o   o  \
    |    ^    |
     \  ---  /
ART
```

`HEAD` is four rows, and the eyes must stay on row 1 — that is the row the
blink swaps for `EYES_SHUT`. `BODY` and `FEET` are drawn as-is. Width,
centring, walk bounds and the erase band are all derived from the parts, so
adding or removing a row cannot desync them; but keep the parts centre-aligned
on the same column, or the waddle will look lopsided.

## Requirements

- `bash` 4.0+ (`mapfile`, indexed arrays)
- `sleep` — animation only
- `stty` or `tput` — optional, only for reading the terminal size

## Development

```sh
shellcheck -S style Linux      # the script is shellcheck-clean
./tests/readme-sync.sh         # README usage and art blocks match the output
./Linux -p | od -c             # no escape sequences on the plain path
```

CI runs both checks on every push and pull request.

## License

MIT — see [LICENSE](LICENSE).
