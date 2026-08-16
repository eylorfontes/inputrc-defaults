# inputrc-defaults

Readline defaults for bash history search. The repository holds one
`.inputrc` plus an installer and validation scripts, so the bindings can
be reviewed before they land in a home directory.

## What it changes

- Up and down arrows search history by prefix instead of walking every entry.
- `Ctrl-r` and `Ctrl-s` keep incremental reverse and forward search.
- `Ctrl-l` clears the screen without dropping the current line.
- Completion is case-insensitive and stops ringing the bell.
- History is capped at 20000 entries.

## Usage

```
git clone https://github.com/eylorfontes/inputrc-defaults
cd inputrc-defaults
./install.sh --dry-run
./install.sh
```

An existing `~/.inputrc` is copied to a timestamped backup first. Reload
without opening a new shell:

```
bind -f ~/.inputrc
```

## Layout

- `.inputrc` — readline bindings
- `install.sh` — idempotent copy with `--dry-run` and `--target`
- `config/inputrc.yml` — settings in reference form
- `scripts/check.sh` — syntax and binding checks
- `tests/test_inputrc.sh` — regression tests

## Caveats

- macOS ships bash 3.2, so bracketed paste and colored completion may be ignored.
- `$include /etc/inputrc` is skipped when that file is missing.
- Only the emacs keymap is configured; vi mode users should not install this.
- Other tools that write `~/.inputrc` will overwrite these bindings.

## Tests

```
./scripts/check.sh
./tests/test_inputrc.sh
```

MIT licensed.
