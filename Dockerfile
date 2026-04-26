# Tiny init-container helper image for K8s pods that need to substitute
# secrets into config files at startup.
#
# Why this exists:
#   Many of our deployments use `alpine:3.X` as an init container and run
#   `apk add --no-cache gettext` at startup to get envsubst. That works
#   most of the time but is fragile — when dl-cdn.alpinelinux.org has a
#   transient blip, the init container fails and the pod crashloops until
#   the mirror recovers (we hit this on synapse-federation-sender on
#   2026-04-24).
#
# This image bakes envsubst + curl + jq in at build time, so the init
# container starts immediately with no network dependency at runtime.

FROM alpine:3.21
RUN apk add --no-cache gettext curl jq ca-certificates \
    && rm -rf /var/cache/apk/* /tmp/*

# Default: keep behavior compatible — the image is a drop-in replacement
# for `alpine:3.21` in init containers; the existing `command:` block
# in deployments calls envsubst directly without re-running apk add.
