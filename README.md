# linux-ascii

Print Tux, the Linux mascot, in your terminal. One file, pure bash, no runtime
dependencies — and he hops across if you ask nicely.

```
$ Linux
        .--.
       |o_o |
       |:_/ |
      //   \ \
     (|     | )
    /'\_   _/`\
    \___)=(___/
```

```
$ Linux -a
(tux hops to the middle of the terminal, blinks twice, and settles there)
```

The art is exactly the same in both cases: the animation only *moves* the
penguin, it never redraws him, so the silhouette you like is never distorted.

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
  -a, --animate        hop across the terminal, then settle in the middle
  -l, --loop           keep hopping until interrupted (implies -a)
  -s, --speed SECS     seconds per animation frame (default 0.05)
  -c, --color          always colorize
  -p, --plain          never colorize
  -r, --rainbow        cycle colors while animating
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
Linux -a               # hop to the middle, blink, settle
Linux -l               # hop forever, until you press Ctrl-C
Linux -a -s 0.03       # faster hop
Linux -a -r            # color-cycling hop
Linux -p >> ~/.motd    # plain art in a login banner
```

## The animation

An eight-frame hop, described by one line of code:

```sh
HOP=(0 1 2 2 1 0 0 0)     # rows of lift, per frame
```

Two frames at the apex and two on the ground: the flat top of the arc is what
makes it read as a jump instead of a vibration, and the dwell on landing is
what gives it weight. He blinks on a loose schedule rather than every hop, and
on arrival he blinks twice before the screen is handed back.

Earlier versions tried to *waddle* — sliding the sprite sideways, then swaying
split body parts. Both looked wrong with this art: the seven-line Tux is drawn
in three-quarter view, so shifting any part of it visibly skews the outline.
Moving him vertically is the only motion that leaves every pixel exactly where
the artist put it.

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

The art is one heredoc near the top of `Linux`, and `TUX_BLINK` is the same
penguin with closed eyes (keep the two the same width so blinking does not
shift anything):

```sh
mapfile -t TUX <<'ART'
        .--.
       |o_o |
       ...
ART
```

Width, centring, hop bounds and the erase band are all derived from the art,
so adding or removing a line cannot desync them.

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
