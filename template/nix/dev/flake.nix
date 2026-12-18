# The dev shell's own inputs. The root flake's `dev` partition reads them
# through flake-parts, so they live in this lock and never in the root one,
# which every project generated from the template copies. Nothing here is
# built from this flake: update an input with
# `nix flake update --flake ./nix/dev <input>`.
{
  inputs = {
    # Live flake: cargo-crap is crates.io-only and built by this wrapper.
    cargo-crap-nix.url = "github:mlavrinenko/cargo-crap-nix";
    # QA tools direct from their own flakes, never through qahq. Revisions
    # match qahq v0.10.0's compatible pins; `inputs.qahq.follows = ""` cuts
    # the qahq input those flakes still declare for their own dev shells.
    canibump = {
      url = "github:mlavrinenko/canibump/023888b4dcfea679a6e7a4245305ffa52afdc3f6";
      inputs.qahq.follows = "";
    };
    ejectest = {
      url = "github:mlavrinenko/ejectest/0751574e4083cd6cd4850458956b263e79ec8d86";
      inputs.qahq.follows = "";
    };
    # Upstream 5.4.3 dropped `--merge-baseline`; the copied merge driver
    # unions the baseline through jq instead.
    jscpd.url = "github:kucherenko/jscpd/v5.4.3";
    linecop.url = "github:mlavrinenko/linecop/19399806d052c2ee7d0e8fd632e467432ab88631";
    # Published mindtape matching qahq v0.10.0's lock (0.6.0); the shell
    # includes it only when task_tracker == "mindtape".
    mindtape.url = "github:mlavrinenko/mindtape/c08a1abf4f6f1b9a9d3f7f19146e12449789fffe";
    mmz = {
      url = "github:mlavrinenko/mmz/1cb9d66eca77686c2736371513f3fcc8d6ee066f";
      inputs.qahq.follows = "";
    };
    outdatty = {
      url = "github:mlavrinenko/outdatty/0d54ea93bf3f0bd7f1424c232c749620e3638962";
      inputs.qahq.follows = "";
    };
  };

  outputs = _: { };
}
