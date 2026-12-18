{
  description = "Standalone Nix packages for Blender, FreeCAD, Hetzner DNS, and Purelymail MCP servers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    harbor = {
      url = "git+https://github.com/caniko/harbor.git?ref=feat/harbor-monorepo-components&rev=e39fec7d8882fb2b87943ebcc3376767cdcb5f8a&submodules=1";
      flake = false;
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    flake-parts,
    treefmt-nix,
    harbor,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = ["x86_64-linux" "aarch64-linux"];

      flake.overlays.default = final: _prev: let
        pkgs = final;
      in
        import ./pkgs/blender-mcp {inherit pkgs;}
        // import ./pkgs/freecad-mcp {inherit pkgs;}
        // {
          hetzner-mcp-dns = import ./pkgs/hetzner-mcp {inherit pkgs;};
          purelymail-mcp-server = import ./pkgs/purelymail-mcp-server {inherit pkgs;};
        };

      perSystem = {system, ...}: let
        inherit (nixpkgs) lib;
        pkgs = import nixpkgs {
          inherit system;
          overlays = [self.overlays.default];
          config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) ["hetzner-mcp-dns"];
        };
        treefmt = treefmt-nix.lib.evalModule pkgs (import ./nix/treefmt.nix {inherit harbor;});
      in {
        packages = {
          inherit
            (pkgs)
            blender-mcp
            blender-mcp-extension
            blender-mcp-skill
            blender-mcp-test-env
            freecad-mcp
            freecad-mcp-addon
            hetzner-mcp-dns
            purelymail-mcp-server
            ;
        };

        formatter = treefmt.config.build.wrapper;
        checks =
          import ./nix/checks.nix {inherit pkgs;}
          // {
            formatting = treefmt.config.build.check self;
          };
      };
    };
}
