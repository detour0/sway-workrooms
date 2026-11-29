{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # The central git hooks (templates/git-hooks). Bump: nix flake update githooks
    githooks = {
      url = "git+ssh://forgejo/homelab/templates.git?dir=git-hooks";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      githooks,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
      in
      {
        devShells.default =
          with pkgs;
          mkShell {
            buildInputs = with pkgs; [
              cargo
              rustc
              rustfmt
              clippy
              rust-analyzer
              # tools of the repo hooks (bin/git_hooks); rustfmt is above
              nixfmt
              statix
            ];
            env = {
              # rust-analyzer and others need this variable
              RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
            };

            # Points core.hooksPath at the central git hooks (templates/git-hooks): main checkout, through direnv.
            shellHook = "${githooks.packages.${system}.default}/lib/enable";
          };
      }
    );
}
