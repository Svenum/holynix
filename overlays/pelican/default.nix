_:

_final: prev: {
  pelican-panel = prev.pelican-panel.overrideAttrs (_old: {
    patches = prev.lib.mkForce [ ];
  });
  pelican-wings = prev.pelican-wings.overrideAttrs (_old: {
    patches = [
      (prev.fetchpatch {
        url = "https://github.com/pelican/wings/commit/04290ba6518c2f5a2d5e282d8305377595ff5e65.patch";
        hash = "sha256-iwkWukBCjCU9SKcnIW0y5VP8zIHII6vWmoblYPHppYY=";
      })
    ];
  });
}
