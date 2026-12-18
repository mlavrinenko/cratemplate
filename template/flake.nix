{
  inputs = {
    flake-parts = {
      url = "github:hercules-ci/flake-parts/f20dc5d9b8027381c474144ecabc9034d6a839a3";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    naersk = {
      url = "github:nix-community/naersk";
      inputs.nixpkgs.follows = "nixpkgs";
      # naersk's own toolchain option, unused here: the build takes nixpkgs'
      # rustc and cargo.
      inputs.fenix.follows = "";
    };
    # Pinned so a tool or nixpkgs bump cannot drag the project's nixpkgs with
    # it: a branch URL is deduplicated across the lock.
    nixpkgs.url = "github:NixOS/nixpkgs/02f5696b0e6097e589076d886b317b83ff0437d7";
  };

  outputs =
    inputs@{
      flake-parts,
      naersk,
      nixpkgs,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ flake-parts.flakeModules.partitions ];

      # nixpkgs 26.11 dropped x86_64-darwin; keep the systems it still builds.
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      # `nix develop` loads the dev partition, and with it nix/dev's tool
      # inputs; `nix build` and `nix run` never do.
      partitionedAttrs.devShells = "dev";
      partitions.dev = {
        extraInputsFlake = ./nix/dev;
        module = ./nix/dev/shell.nix;
      };

      perSystem =
        { pkgs, ... }:
        let
          naersk' = pkgs.callPackage naersk { };
        in
        {
          # The same nixfmt the dev shell and `just tools::nix-fmt-check` use, so
          # `nix fmt` cannot disagree with the gate.
          formatter = pkgs.nixfmt;

          # For `nix build` & `nix run`. naersk cannot build a crate whose
          # manifest takes a git dependency, so `nix build` fails on one; a crate
          # that takes one needs a different builder. The template has none, so
          # the package keeps naersk. canibump:naersk-git - switch builders when
          # naersk can. `pname` is set because a virtual workspace
          # has no root `[package]`: naersk then falls back to
          # `rust-workspace-unknown` and `nix run` looks for a binary of that name.
          # It names the binary `nix run` starts, so point it at the right crate's
          # when the project becomes a workspace. The version is the workspace's,
          # else the package's.
          packages.default = naersk'.buildPackage {
            src = ./.;
            pname = "{{project-name}}";
            version =
              let
                cargoToml = builtins.fromTOML (builtins.readFile ./Cargo.toml);
              in
              cargoToml.workspace.package.version or cargoToml.package.version;
          };
        };
    };
}
