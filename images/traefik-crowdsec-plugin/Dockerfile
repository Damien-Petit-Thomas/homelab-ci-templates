# Init-container image carrying the CrowdSec bouncer Traefik plugin source,
# for Traefik local plugins. The archive is fetched and checked against a
# pinned SHA-256 at BUILD time: Traefik never downloads code from the plugin
# catalog when it starts, and a changed upstream archive fails the build.
FROM alpine:3.24.3@sha256:be2656061b536c1883c4034790e21d0a09c5aaaf51968b89368a3c0371ea2c9a AS fetch

ARG PLUGIN_VERSION=1.8.5
ARG PLUGIN_SHA256=aad878b5a1ff9e2e6dd1258748b57479a50ba39b03558598ffff13d0a69829ad
ARG MODULE=github.com/maxlerebourg/crowdsec-bouncer-traefik-plugin

RUN wget -q -O /tmp/plugin.tgz \
      "https://${MODULE}/archive/refs/tags/v${PLUGIN_VERSION}.tar.gz" \
 && echo "${PLUGIN_SHA256}  /tmp/plugin.tgz" | sha256sum -c - \
 && mkdir -p "/plugin/src/${MODULE}" \
 && tar -xzf /tmp/plugin.tgz --strip-components=1 -C "/plugin/src/${MODULE}" \
 && cd "/plugin/src/${MODULE}" \
 && grep -qx "import: ${MODULE}" .traefik.yml \
 && grep -q "pluginVersion = \"v${PLUGIN_VERSION}\"" version.go \
 && rm -rf .github examples tests docker-compose*.yml \
 && find . -name '*_test.go' -delete

FROM alpine:3.24.3@sha256:be2656061b536c1883c4034790e21d0a09c5aaaf51968b89368a3c0371ea2c9a

ARG PLUGIN_VERSION=1.8.5
LABEL org.opencontainers.image.description="CrowdSec bouncer Traefik plugin v${PLUGIN_VERSION}, vendored for Traefik local plugins"

RUN adduser -D -H -u 10001 plugin
COPY --from=fetch /plugin /plugin
COPY --chmod=0755 install-plugin.sh /usr/local/bin/install-plugin

USER 10001
ENTRYPOINT ["/usr/local/bin/install-plugin"]
