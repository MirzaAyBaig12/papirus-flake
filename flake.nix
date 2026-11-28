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
      lib = pkgs.lib;

      # One source of truth for every folder colour papirus-folders accepts.
      # Used here and by the CI cache push (scripts/update.sh / workflow).
      colors = lib.filter (c: c != "") (
        lib.splitString "\n" (builtins.readFile ./colors.txt)
      );

      # `base` is nixpkgs' own derivation: packages/papirus-git.nix only
      # swaps its src for the flake input (everything else is untouched).
      mkPapirus = { color ? null }:
        pkgs.callPackage ./packages/papirus-git.nix (
          {
            base = pkgs.papirus-icon-theme;
            inherit papirus-src;
          }
          // lib.optionalAttrs (color != null) { inherit color; }
        );

      # papirus-git-<colour> for every entry in colors.txt.
      variants = lib.listToAttrs (
        map (color: {
          name = "papirus-git-${color}";
          value = mkPapirus { inherit color; };
        }) colors
      );
    in
    {
      packages.${system} =
        {
          papirus-git = mkPapirus { };
        }
        // variants
        // {
          default = self.packages.${system}.papirus-git;
        };

      # Drop-in replacement for nixpkgs' papirus-icon-theme, built from master.
      # All papirus-git-<colour> variants are exposed too. The usual
      # `.override { color = "violet"; }` still works on the replacement.
      overlays.default = final: prev:
        {
          papirus-git = final.callPackage ./packages/papirus-git.nix {
            base = prev.papirus-icon-theme;
            inherit papirus-src;
          };
        }
        // lib.listToAttrs (
          map (color: {
            name = "papirus-git-${color}";
            value = final.callPackage ./packages/papirus-git.nix {
              base = prev.papirus-icon-theme;
              inherit papirus-src;
              inherit color;
            };
          }) colors
        )
        // {
          papirus-icon-theme = final.papirus-git;
        };
    };
}
