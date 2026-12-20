# morse-perl

Converts text to Morse code and back from the command line, and can play it as tones. It's a Perl port of [morse](https://github.com/Samoan-Radio-Shack/morse), without the GUI, and runs on macOS, Windows and Linux with Perl 5.16 or later and nothing else.

```
$ perl bin/morse encode "Hello World"
┌─ Input (Text) ────────────────────────────────────────
│  Hello World
├─ Output (Morse) ──────────────────────────────────────
│  .... . .-.. .-.. --- / .-- --- .-. .-.. -..
└────────────────────────────────────────────────────────
```

## Run it

macOS and most Linux systems have Perl already. On Windows, install [Strawberry Perl](https://strawberryperl.com). Then, from this folder:

```bash
perl bin/morse encode "Hello World"
perl bin/morse decode ".... . .-.. .-.. --- / .-- --- .-. .-.. -.."
perl bin/morse encode --play "SOS"
perl bin/morse --help
```

To put `morse` on your `PATH`:

```bash
perl Makefile.PL && make && make test && make install
```

With Strawberry Perl, use `gmake` in place of `make`.

## Morse format

`.` is a dot and `-` a dash, one space separates letters, and ` / ` separates words. It knows A to Z in either case, 0 to 9, and `. , ? ! - / @ ( )`. [SPEC.md](SPEC.md) has every rule, and every error message.

## Sound

`--play` plays a 700 Hz tone at about 20 words a minute, through the system's own player: `afplay` on macOS, PowerShell on Windows, and on Linux the first of `paplay`, `pw-play`, `aplay`, `play` and `ffplay` it finds. With none of those, it prints a warning and skips the sound.

## Tests

```bash
prove -l t
```

They cover the conversion, the WAV it plays and the command line, and CI runs them on all three systems. None plays sound.

## License

MIT, as [morse](https://github.com/Samoan-Radio-Shack/morse) is. See [LICENSE](LICENSE).
