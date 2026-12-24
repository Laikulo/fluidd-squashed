# Squashed Fluidd

## SYNOPSIS

Tooling squashfs releases of [Fluidd](https://github.com/fluidd-core/fluidd)

## Squashes

The squash bundles are world-readable, owned by root, and all timestamps are set to that of the commit it was built from. This in in an attempt to render them semi-reproducable.

~~The `-stock` squash is comparable to the `fluidd.zip` provided by upstream.~~

~~The `-prefix` squash is built to be served at `/fluidd`.~~

As of 1.38.1, both builds generate identical output.

As of 1.39.0, the app is only built once, and the legacy paths are symlinked (and uploaded to GH as release artifacts).

## Building

On a system with `make`, `git`, `podman`, `mksquashfs`, and at least 1000 subuids/subgids for the current user:

```bash
git clone https://github.com/Laikulo/fluidd-squashed.git
cd fluidd-squashed.git
make
```

## Usage

```bash
mount fluidd-VERSION.sfs /srv/www/fluidd
```

## Prebuild squashes
Only full releases from upstream will be published here, they will be attached to github releases with the same name as the parent project.

The tags of these releases will point to the tool version that was used to build them, including an upstream-ref. This may not be the tooling used to create the github release itself.

## Containers
The squashes are also used to produce two containers.
These containers are considered 'downstream' of the squashes.

### `fluidd-htdocs` (htdocs.container.d)
A data-only container with the contents of the squash.

### `fluidd` (httpsrv.container.d)
A simple http server (darkhttpd) with the fluid htdocs preloaded

## Release Cadence

There is currently no offical timeline, but three business days after the upstream release (excluding vacation/holidays) is an aspirational goal.
