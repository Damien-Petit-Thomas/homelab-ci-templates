# traefik-crowdsec-plugin

Init-container image carrying the source of the
[CrowdSec bouncer Traefik plugin](https://github.com/maxlerebourg/crowdsec-bouncer-traefik-plugin)
(v1.8.5), installed as a Traefik **local plugin**. Traefik then loads the
middleware without downloading anything from the plugin catalog at startup
([ADR 0006](../../docs/adr/0006-vendored-traefik-plugin.md)).

| Variable | Default | Meaning |
|---|---|---|
| `PLUGINS_DIR` | `/plugins-local` | Traefik local plugins directory, usually an `emptyDir` shared with Traefik |

- **Output**: `<PLUGINS_DIR>/src/github.com/maxlerebourg/crowdsec-bouncer-traefik-plugin`,
  the layout Traefik expects for `experimental.localPlugins.<name>.moduleName`.
- **Integrity**: the upstream archive is checked against a pinned SHA-256 at
  build time; the build also fails if the module path or the plugin version
  inside the archive differ from the expected ones. Test files and examples
  are dropped.
- **Exit codes**: `0` on success (idempotent); `1` with an explicit message if
  the plugins directory is missing or not writable.
- Runs as uid `10001`, compatible with `readOnlyRootFilesystem: true`.
- Behaviour tests: `test.sh` (run by CI before every publication).
- **Permissions**: the installed tree is made world-readable (`a+rX`), since
  Traefik reads it under its own uid.
- **Updating the plugin**: change `PLUGIN_VERSION` in both stages of the
  `Dockerfile` and `PLUGIN_SHA256` in the `fetch` stage, then bump `VERSION`.

Verify provenance before use:

    gh attestation verify oci://ghcr.io/damien-petit-thomas/traefik-crowdsec-plugin:<version> --owner Damien-Petit-Thomas
