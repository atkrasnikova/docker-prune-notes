# docker-prune-notes

Docker cleanup is a small shell utility for inspecting and removing dangling images and stopped containers. The implementation is intentionally conservative: it lists candidates first, applies a configurable item cap, and asks for confirmation before any removal.

## Motivation

Long-lived development hosts accumulate exited containers and untagged image layers. Manual `docker rm` / `docker rmi` sessions are error-prone because identifiers are easy to mix. This utility narrows the scope to two well-defined classes of disposable resources.

## Behaviour

- `bin/docker-prune` reads a flat YAML configuration from `config/prune.yml` unless `--config` is supplied.
- Candidates are stopped containers (`exited` or `created`) and dangling images only.
- The `max_items` setting bounds each category independently; the default is 50.
- `--dry-run` prints identifiers and exits without invoking Docker removal commands.
- `--yes` bypasses the interactive prompt; without it, the default is to abort.
- Exit code `0` means nothing remained or cleanup completed, `1` means the user aborted, and `2` means invalid input.

## Usage

```sh
bin/docker-prune --dry-run
bin/docker-prune --yes
bin/docker-prune --config ./config/prune.yml
```

A short session might look like this:

```text
stopped containers: 2
dangling images: 3
Remove these resources? [y/N] y
cleanup complete
```

## Configuration

The file is a flat key/value YAML subset. Supported keys are `confirm` and `max_items`. The loader ignores comments and blank lines. It is not a general YAML parser.

## Caveats

The utility shells out to the local `docker` CLI and inherits its daemon permissions. It does not remove volumes, networks, build cache, or running containers. Test coverage focuses on configuration parsing, identifier limiting, and helper behaviour rather than live daemon operations.

## Tests

```sh
bash tests/test_cleanup.sh
```
