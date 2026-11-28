{
  description = "Papirus icon theme built from upstream master";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # The upstream source tree, pinned to the tip of its default branch
    # (`master`) in flake.lock. scripts/update.sh refreshes this input.
    papirus-src = {
      url = "github:PapirusDevelopmentTeam/papirus-icon-theme/master";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, papirus-src, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = {
        # `base` is nixpkgs' own derivation: packages/papirus-git.nix only
        # swaps its src for the flake input (everything else is untouched).
        papirus-git = pkgs.callPackage ./packages/papirus-git.nix {
          base = pkgs.papirus-icon-theme;
          inherit papirus-src;
        };
        # Catppuccin-mauve-matched variant; cached in CI too so configs that
        # override `color = "magenta"` get a cache hit.
        papirus-git-magenta = pkgs.callPackage ./packages/papirus-git.nix {
          base = pkgs.papirus-icon-theme;
          inherit papirus-src;
          color = "magenta";
        };
        default = self.packages.${system}.papirus-git;
      };

      # Drop-in replacement for nixpkgs' papirus-icon-theme, built from master.
      # The usual `.override { color = "violet"; }` still works on it.
      overlays.default = final: prev: {
        papirus-git = final.callPackage ./packages/papirus-git.nix {
          base = prev.papirus-icon-theme;
          inherit papirus-src;
        };
        papirus-icon-theme = final.papirus-git;
      };
    };
}
