# Architecture decision records

Short records of non-obvious decisions: context, decision, consequences and
rejected alternatives. Superseded records are kept, with their successor noted.

| ADR | Decision | Status |
|---|---|---|
| [0001](0001-bake-ca-into-job-image.md) | Bake the homelab CA into the Gitea job image | Accepted |
| [0002](0002-zizmor-native-on-gitea.md) | Run zizmor natively on non-GitHub forges | Accepted |
| [0003](0003-gitea-workflow-copies.md) | Per-forge workflow copies | Superseded (removed in 2.0.0) |
| [0004](0004-solo-maintainer-branch-protection.md) | Branch protection for a single maintainer | Accepted |
| [0005](0005-release-versioning.md) | SemVer releases with a moving major tag | Accepted |
| [0006](0006-vendored-traefik-plugin.md) | Vendor the CrowdSec Traefik plugin in an image | Accepted |
