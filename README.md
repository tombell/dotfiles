<p align="center">
    <img src="docs/dotfiles.png" alt="dotfiles" width="600">
</p>

# dotfiles

These are my dotfiles for macOS and Linux.

## Setup

The laptop setup links `~/.rcrc` to a profile in [`.rcm`](.rcm). For an existing checkout without `~/.rcrc`, link the profile once. Replace `pyra` with `mythra`, `brighid`, `arch` or `rpi` as appropriate.

```fish
ln -s ~/.dotfiles/.rcm/pyra ~/.rcrc
```

Preview with `lsrc -F` and apply with `rcup`. On the Pi use `rcup -K` to skip hooks. Run the sync immediately after moving to host directories so existing backup links point to the new paths.

On Mythra, remove the old Pyra link only if it still points to the retired location.

```fish
if test -L ~/.local/bin/pyra-backup; and test (readlink ~/.local/bin/pyra-backup) = "$HOME/.dotfiles/tag-personal/local/bin/pyra-backup"
    unlink ~/.local/bin/pyra-backup
end
```

## Layout

- [`.rcm/common`](.rcm/common) defines exclusions and directory symlinks. Neovim files are linked individually.
- `tag-*` directories hold shared platform, role and AI settings.
- `host-*` directories hold machine-specific scripts. The Mac and Pi profiles pin the host name. Arch uses the system hostname.
