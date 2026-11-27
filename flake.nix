{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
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
              # tools of the git hooks (bin/git_hooks); rustfmt is above
              betterleaks
              nixfmt
              statix
            ];
            env = {
              # rust-analyzer and others need this variable
              RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
            };

            # Enables the git hooks (bin/git_hooks) in this clone; a no-op once they are.
            shellHook = ''
              if [ "$(git config --get core.hooksPath)" != bin/git_hooks ] && [ -d "$(git rev-parse --show-toplevel 2>/dev/null)/bin/git_hooks" ]; then
                git config core.hooksPath bin/git_hooks && echo "git hooks enabled (core.hooksPath = bin/git_hooks)"
              fi
            '';
          };
      }
    );
}
