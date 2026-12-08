# dotfiles

Configuration files and the scripts that install them.

| Folder | What |
|---|---|
| [linux/](linux/README.md) | An Ubuntu 26.04 laptop running the niri compositor |

## Quick start (Linux)

```sh
git clone https://github.com/HugeLetters/dotfiles ~/dotfiles
~/dotfiles/linux/install.sh
```

Keep the clone where it is: the configs in `$HOME` are symlinks into it.

## Committing

This repo is public. Turn on the secret check once per clone (needs [gitleaks](https://github.com/gitleaks/gitleaks)):

```sh
git config core.hooksPath .githooks
```

## Licence

[MIT](LICENSE), except [niri's config](linux/config/niri/.config/niri/config.kdl), which is
niri's default config with edits and stays under [GPL-3.0](https://github.com/niri-wm/niri/blob/v26.04/LICENSE).
