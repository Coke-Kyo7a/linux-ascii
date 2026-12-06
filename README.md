# linux-ascii

Print Tux, the Linux mascot, in your terminal. One file, pure bash, no runtime
dependencies — and he waddles if you ask nicely.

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
(tux waddles across your terminal, then stays put)
```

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
  -a, --animate        waddle Tux across the terminal, then exit
  -s, --speed SECS     seconds per animation frame (default 0.06)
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
Linux -a               # waddle across the screen, then print the static Tux
Linux -a -s 0.03 -r    # fast, rainbow-colored waddle
Linux -p >> ~/.motd    # plain art in a login banner
```

## Behavior notes

- **Color** is on only when stdout is a terminal and `NO_COLOR` is unset
  (see [no-color.org](https://no-color.org)). `-c` / `-p` override it.
- **Animation** requires a terminal. Piped output falls back to the static
  penguin, so `Linux -a | tee file` never writes escape sequences into a file.
- **Terminal size** comes from `stty`, then `tput`, then `$COLUMNS`/`$LINES`,
  then 80×24. If the window is too small for the penguin, `-a` quietly prints
  the static version instead of a garbled half-penguin.
- **Clean exit**: animation runs on the alternate screen, the cursor is always
  restored, and Ctrl-C is cleaned up via `trap`. No leftover `^[[?25l` ghosts
  in your prompt.
- **Zero external commands** on the default path — no `cat`, no `echo`, just
  bash builtins. Animation additionally needs `sleep`.

## Customizing

The art lives in one heredoc near the top of `Linux`:

```sh
mapfile -t TUX <<'ART'
        .--.
       |o_o |
       ...
ART
```

Change the lines and everything follows: width, centering, animation bounds and
erasing are all derived from the art itself, so you can't desync them by
editing. Two rules: keep the lines quoted (`'ART'`, not `ART`) so `$` and
backticks stay literal, and keep every line within the terminal width you care
about.

## Requirements

- `bash` 4.0+ (`mapfile`, indexed arrays)
- `sleep` — animation only
- `stty` or `tput` — optional, only for reading the terminal size

## Development

```sh
shellcheck -S style Linux      # the script is shellcheck-clean
./tests/readme-sync.sh         # README usage block matches `Linux -h`
./Linux -p | od -c             # no escape sequences on the plain path
```

CI runs both checks on every push and pull request.

## License

MIT — see [LICENSE](LICENSE).
