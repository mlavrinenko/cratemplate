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
    # Pinned so a tool bump cannot drag the project's nixpkgs with it: a
    # branch URL is deduplicated across the lock.
    nixpkgs.url = "github:NixOS/nixpkgs/9f11f828c213641c2369a9f1fa31fe31557e3156";
    # Direct QA tools, pinned to the revisions qahq v0.10.0 locked. Each is
    # its own flake input, so a tool upgrade is an ordinary lock bump.
    linecop.url = "github:mlavrinenko/linecop/19399806d052c2ee7d0e8fd632e467432ab88631";
    mmz = {
      url = "github:mlavrinenko/mmz/1cb9d66eca77686c2736371513f3fcc8d6ee066f";
      # mmz declares qahq for its own dev shell; the root shell only takes
      # the package, so cut qahq out of this lock.
      inputs.qahq.follows = "";
    };
  };

  outputs =
    {
      flake-utils,
      mindtape,
      nixpkgs,
      linecop,
      mmz,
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
            # The two QA tools the root repo's own checks run. Both are direct
            # inputs, pinned in flake.lock and available on
            # mlavrinenko.cachix.org.
            mmz.packages.${system}.default
            # linecop 0.9.1: `just check-docs` enforces both .linecop.yaml files.
            linecop.packages.${system}.default
          ]
          ++ (with pkgs; [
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
