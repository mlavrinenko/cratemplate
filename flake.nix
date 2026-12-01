{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    # Mindtape's own lock rev: its CI cache answers against this nixpkgs, not
    # the project's.
    nixpkgs-mindtape.url = "github:NixOS/nixpkgs/2343bbb58f99267223bc2aac4fc9ea301a155a16";
    mindtape = {
      url = "github:mlavrinenko/mindtape/v0.5.0";
      inputs.nixpkgs.follows = "nixpkgs-mindtape";
    };
    mmz.url = "github:mlavrinenko/mmz";
    # Pinned so a tool bump cannot drag the project's nixpkgs with it: a
    # branch URL is deduplicated across the lock.
    nixpkgs.url = "github:NixOS/nixpkgs/9f11f828c213641c2369a9f1fa31fe31557e3156";
    qahq.url = "github:mlavrinenko/qahq/db3ad7eeba1634477f88eb2c78a330f8430a6b64";
  };

  outputs =
    {
      flake-utils,
      mindtape,
      mmz,
      nixpkgs,
      qahq,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = (import nixpkgs) {
          inherit system;
        };
      in
      let
        shell = pkgs.mkShell {
          nativeBuildInputs = [
            mindtape.packages.${system}.default
            mmz.packages.${system}.default
            # linecop 0.7.0: `just check-docs` enforces both .linecop.yaml files.
            qahq.packages.${system}.linecop
          ] ++ (with pkgs; [
            # `just lint::workflows` and `just lint::shellcheck` in template/.
            actionlint
            shellcheck
            just
            tokei
            jq
            cargo-generate
          ]);
        };
      in
      {
        devShells.default = shell;
        # Compat alias for older Nix versions that don't resolve devShells.default
        devShell = shell;
      }
    );
}
