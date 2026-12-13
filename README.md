## shell on any machine with nix

nushell, neovim, yazi, broot, git and the cli tools, via standalone home-manager:

```sh
nix --extra-experimental-features 'nix-command flakes' run home-manager/master -- \
  switch --impure --flake github:estebanheish/dots#shell
```

Use `#shell-aarch64` on ARM. `--impure` is needed because the user and home
directory are read from `$USER`/`$HOME`. nushell is installed but not made the
login shell; run `nu`, or add it to `/etc/shells` and `chsh -s $(which nu)`.

# nix
```sh
sh <(curl -L https://nixos.org/nix/install) --daemon
```
