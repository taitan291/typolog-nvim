{vimUtils}:
vimUtils.buildVimPlugin {
  pname = "typolog-nvim";
  version = "0.1.0";

  src = ./.;
  passthru.python3Dependencies = ps: [ps.pynvim];
}
