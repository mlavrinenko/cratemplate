{
  # The project's own packages are not on cache.nixos.org: mindtape comes from
  # mlavrinenko.cachix.org, qahq's tools from qahq.cachix.org. Without them a
  # cold CI run compiles both from source, which is most of `just check-tasks`.
  # Inert unless the client sets accept-flake-config; CI does.
  nixConfig = {
    extra-substituters = [
      "https://mlavrinenko.cachix.org"
      "https://qahq.cachix.org"
    ];
    extra-trusted-public-keys = [
      "mlavrinenko.cachix.org-1:vNcY3Nf5Y1J0D30uNAwrw44CBHbHDd1tGiA18ANz4XY="
      "qahq.cachix.org-1:m43yxxOk1vih9jTZmKXZXgHSSKsW/rNVZUqgXqrELM8="
    ];
  };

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
    # qahq owns its nixpkgs pin; following the project's would miss
    # qahq.cachix.org. Pinned to qahq v0.10.0's lock rev.
    qahq = {
      url = "github:mlavrinenko/qahq/v0.10.0";
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/619c39f6eac5d1ed6b8f073a9414baf7034b2356";
    };
  };

  outputs =
    {
      flake-utils,
      mindtape,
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
            # mmz comes from qahq, not its own input: qahq's build is on
            # qahq.cachix.org, while a separate `github:mlavrinenko/mmz` input
            # resolved to an uncached 0.10.0 and compiled from source.
            qahq.packages.${system}.mmz
            # linecop 0.9.1: `just check-docs` enforces both .linecop.yaml files.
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
