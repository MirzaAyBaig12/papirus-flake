# papirus-flake

[Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) icon
theme built from the tip of upstream's default branch (`master`) instead of a
release tag, packaged the same way as nixpkgs' `papirus-icon-theme` (folder
recolouring via `papirus-folders` and generated GTK icon caches).

A GitHub Action refreshes the pinned `master` snapshot every two days via
`scripts/update.sh`, then checks the flake and builds the package.

## Usage

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    papirus-flake = {
      url = "github:MirzaAyBaig12/papirus-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

The overlay drops in a replacement for `pkgs.papirus-icon-theme` built from
`master` (and also exposes it as `pkgs.papirus-git`):

```nix
{ inputs, ... }:
{
  nixpkgs.overlays = [ inputs.papirus-flake.overlays.default ];
}
```

The usual nixpkgs `color` override still works on the replacement:

```nix
nixpkgs.overlays = [
  inputs.papirus-flake.overlays.default
  (final: prev: {
    papirus-icon-theme = prev.papirus-icon-theme.override { color = "magenta"; };
  })
];
```

Or use the package directly: `nix run github:MirzaAyBaig12/papirus-flake#papirus-git`
(no launcher — it installs icons into `$out/share/icons`).

## Other colours

`papirus-folders` supports blue, grey, red, purple, green, orange, yellow,
teal, black, white and violet. Pass one as the `color` argument to change the
folder icons at build time.

## Binary cache

Every time the updater sees a new upstream `master` commit it bumps the flake
input, builds `papirus-git` (and `papirus-git-magenta`, the Catppuccin-mauve
match) and pushes both to the public
[`papirus-git`](https://papirus-git.cachix.org) Cachix cache. To use it:

```nix
nix.settings = {
  extra-substituters = [ "https://papirus-git.cachix.org" ];
  extra-trusted-public-keys = [
    "papirus-git.cachix.org-1:f2BFXEphzB+InihRq1UtAS2ExPvjTzQN4vGqwzQ31qQ="
  ];
};
```

Changing `color` to anything other than `magenta` produces a different
derivation, so those variants won't hit this cache.
