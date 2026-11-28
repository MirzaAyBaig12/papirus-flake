{
  base,
  papirus-src,
  color ? null,
}:

# Reuse nixpkgs' papirus-icon-theme derivation itself: same installPhase,
# papirus-folders recolouring, GTK icon caches, inputs, updateScript and meta.
# The only changes are the source (upstream's default branch, `master`) and
# the package name/version. `color` stays a normal nixpkgs-style argument so
# `papirus-icon-theme.override { color = "magenta"; }` keeps working in overlays.
(base.override { inherit color; }).overrideAttrs (old: {
  pname = "papirus-git";
  version = "master-${papirus-src.shortRev or "unknown"}";
  src = papirus-src;
})
