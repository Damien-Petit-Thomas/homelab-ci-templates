# 0006. Vendor the CrowdSec Traefik plugin in an image

**Status:** Accepted

## Context
Traefik loads middleware plugins in two ways. Catalog plugins are downloaded
from plugins.traefik.io when Traefik starts, selected by a version string.
Local plugins are read from a directory inside the Traefik container.

The homelab puts a CrowdSec AppSec middleware (WAF) in front of every route.
With a catalog plugin, a Traefik restart depends on an external service, and
the code that runs is identified by a mutable version label, not by a hash.

## Decision
- Publish `traefik-crowdsec-plugin`, an init-container image that copies the
  plugin source into Traefik's local plugins directory.
- The upstream archive is pinned by SHA-256 and checked at build time; the
  build also asserts the module path and the plugin version.
- The image is built, tested, signed with build provenance and pinned by
  digest like the other images of this repository.

## Consequences
- Traefik starts with no network access to the plugin catalog, and runs
  exactly the reviewed archive.
- Plugin updates are explicit: new version, new hash, new image version, then
  a digest bump in the consumer.
- Rejected: the catalog (startup dependency, no hash pinning); a `hostPath`
  plugin directory (state on nodes, outside Git); an `inlinePlugin` ConfigMap
  (the plugin has nested packages and a vendor tree).
