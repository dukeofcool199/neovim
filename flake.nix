{
  description = "Jenkin Schibels Neovim configuration - Nixvim";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    neovim-src = {
      url = "github:neovim/neovim/release-0.13";
      flake = false;
    };

    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.neovim-src.follows = "neovim-src";
    };
  };

  outputs = {
    self,
    nixpkgs,
    nixvim,
    neovim-nightly-overlay,
    ...
  }: let
    systems = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    packages = forAllSystems (system: let
      pkgs = import nixpkgs {
        inherit system;
        config = {allowUnfree = true;};
      };
      nixvim' = nixvim.legacyPackages.${system};
      gitRev =
        if self ? rev
        then self.rev
        else if self ? dirtyRev
        then builtins.substring 0 40 self.dirtyRev
        else "0000000000000000000000000000000000000000";
      nvim = nixvim'.makeNixvimWithModule {
        inherit pkgs;
        module = {
          imports = [./config];
          package = neovim-nightly-overlay.packages.${system}.default;
        };
        extraSpecialArgs = {inherit gitRev;};
      };
      notes = pkgs.writeShellScriptBin "notes" ''
        cd ~/notes && exec ${nvim}/bin/nvim index.org
      '';
    in {
      default = pkgs.symlinkJoin {
        name = "nixvim";
        paths = [nvim notes];
        meta.mainProgram = "nvim";
      };
      neovim = nvim;
      inherit notes;
    });
  };
}
