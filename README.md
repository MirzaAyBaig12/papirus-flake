# papirus-flake

[Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) icon
theme built from the tip of upstream's default branch (`master`) instead of a
release tag, packaged the same way as nixpkgs' `papirus-icon-theme` (folder
recolouring via `papirus-folders` and generated GTK icon caches).

A GitHub Action refreshes the pinned `master` snapshot every two days via
`scripts/update.sh`, then checks the flake, builds **every folder colour** and
pushes them all to Cachix.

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
`master` (also exposes it as `pkgs.papirus-git`, plus one
`pkgs.papirus-git-<colour>` per colour below):

```nix
{ inputs, ... }:
{
  nixpkgs.overlays = [ inputs.papirus-flake.overlays.default ];
}
```

## Choosing a folder colour

Pick any colour by using the matching package, or by overriding the usual
nixpkgs `color` argument wherever you configure the icon theme:

```nix
# Option 1: ready-made package from the overlay/flake
gtk.iconTheme.package = pkgs.papirus-git-magenta;

# Option 2: nixpkgs-style override (same derivation)
gtk.iconTheme.package = pkgs.papirus-icon-theme.override { color = "magenta"; };
```

Directly from the flake: `nix build github:MirzaAyBaig12/papirus-flake#papirus-git-magenta`
(no launcher — it installs icons into `$out/share/icons`).

The default `papirus-git` uses Papirus's upstream blue. All 25 colours
`papirus-folders` accepts are packaged as `papirus-git-<colour>`:

`adwaita`, `black`, `blue`, `bluegrey`, `breeze`, `brown`, `carmine`, `cyan`,
`darkcyan`, `deeporange`, `green`, `grey`, `indigo`, `magenta`, `nordic`,
`orange`, `palebrown`, `paleorange`, `pink`, `red`, `teal`, `violet`, `white`,
`yaru`, `yellow`.

`magenta` (`#ca71df`) is the closest match to Catppuccin mauve (`#cba6f7`).

## Binary cache

Every time the updater sees a new upstream `master` commit it bumps the flake
input, then builds and pushes the default theme **and all 25 colour variants**
to the public [`papirus-git`](https://papirus-git.cachix.org) Cachix cache. To
use it:

```nix
nix.settings = {
  extra-substituters = [ "https://papirus-git.cachix.org" ];
  extra-trusted-public-keys = [
    "papirus-git.cachix.org-1:f2BFXEphzB+InihRq1UtAS2ExPvjTzQN4vGqwzQ31qQ="
  ];
};
```
