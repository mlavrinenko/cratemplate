<!-- Generated from docs/src/readme.typ by just docs-md. Do not edit; edit the source. -->

# {{project-name}}

<a href="https://github.com/{{gh-username}}/{{project-name}}/actions/workflows/ci.yml"><img src="https://github.com/{{gh-username}}/{{project-name}}/actions/workflows/ci.yml/badge.svg" alt="CI" /></a> <a href="https://crates.io/crates/{{project-name}}"><img src="https://img.shields.io/crates/v/{{project-name}}.svg" alt="crates.io" /></a>

{{description}}

## Install

| **Kind** | **Command** |
| --- | --- |
| Binary | `cargo install {{project-name}}` |
| Library | `cargo add {{crate_name}}` |

A git dependency makes the crates.io install impossible: crates.io rejects a package whose dependency is not published there. A binary with such a dependency has no crates.io path, so release and install its binary instead.

## Usage

| **Kind** | **Example** |
| --- | --- |
| Binary | `{{project-name}}` |
| Library | `{{crate_name}}::greet("world")?;` |

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

{{license}}
