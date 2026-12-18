#import "@local/mindtape:0.4.0": *

#show: task.with(
  title: "Retire qahq from the template and generated projects",
  priority: framework("ice", confidence: 0.8, ease: 5.0, impact: 8.0),
  difficulty: 5,
  estimate: (files: 14),
  status: done(2026, 12, 18)[both validates green; gate fresh],
  tags: ("template", "tooling", "ci", "gating"),
)

= Summary

The template and its generated projects reach every QA tool through one
`qahq` flake input (plus the old `qahq-jscpd` fork for the merge driver), and
the root flake imports qahq for its own dev shell. That hides each tool's
version behind qahq's lock, makes every tool upgrade wait for a qahq release,
and keeps qahq's cache and stale pins in the template's lock.

= Scope

- Pin each QA tool as its own flake input: live
  `github:mlavrinenko/cargo-crap-nix`, upstream
  `github:kucherenko/jscpd/v5.4.3`, and commit-pinned `canibump`, `ejectest`,
  `linecop`, `mmz`, `outdatty` and optional `mindtape`, cutting
  `inputs.qahq.follows = ""` on the tool flakes that still declare `qahq`.
- Move dev-only tool inputs into `template/nix/dev/{flake.nix,flake.lock}`
  behind a flake-parts partition, so `template/flake.lock` carries only
  package inputs and generated projects inherit both locks.
- Replace the built-in `jscpd --merge-baseline` driver, dropped upstream in
  5.4.3, with a `jq` three-way union in `.just/scripts/`.
- Replace `qahq.cachix.org` with `mlavrinenko.cachix.org` in both CI
  workflows, and update mmz/outdatty inputs and comments that name qahq.
