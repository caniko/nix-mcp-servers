{harbor}: {
  # These are Harbor's core-nix, core-toml, and python-python modules.
  # Import the module sources without loading Harbor's other flake inputs.
  imports = [
    (harbor + "/components/core/nix/treefmt/nix.nix")
    (harbor + "/components/core/nix/treefmt/toml.nix")
    (harbor + "/components/python/nix/treefmt/python.nix")
  ];
  projectRootFile = "flake.nix";
}
