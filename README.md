# linux-ascii

Print an ASCII Tux in your terminal. One file, no dependencies, pure bash.

```
        .--.
       |o_o |
       |:_/ |
      //   \ \
     (|     | )
    /'\_   _/`\
    \___)=(___/
```

## Installation

Clone the repo and copy the script into your PATH:

```
git clone https://github.com/Coke-Kyo7a/linux-ascii.git
cd linux-ascii
install -Dm755 Linux ~/.local/bin/Linux
```

For a system-wide install, run `sudo install -Dm755 Linux /usr/local/bin/Linux`.

## Usage

```
Linux
```

No arguments, no options. It just prints a penguin.

## Uninstall

```
rm ~/.local/bin/Linux
```

## Notes

- Requires only bash and `cat`
- Output is plain ASCII, so it renders in any terminal and font
- To change the shape, edit the heredoc in the script

## License

MIT
