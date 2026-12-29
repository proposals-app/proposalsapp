# syntax=docker/dockerfile:1
# eRPC proxy with keyless upstreams for the rindexer; see apps/erpc/erpc.yaml.
#
# The upstream image is distroless (no shell, curl or wget), so the static
# binary is copied onto Alpine to allow a container health check.
FROM ghcr.io/erpc/erpc:0.7.0 AS erpc

FROM alpine:3.22
RUN apk add --no-cache ca-certificates wget \
    && addgroup -g 10001 appgroup \
    && adduser -D -u 10000 -G appgroup appuser
COPY --from=erpc /erpc-server /usr/local/bin/erpc-server
COPY apps/erpc/erpc.yaml /app/erpc.yaml
COPY apps/erpc/health.sh /app/health.sh
USER appuser:appgroup
WORKDIR /app
EXPOSE 4000 4001
HEALTHCHECK --interval=15s --timeout=10s --start-period=60s --retries=3 \
    CMD ["sh", "/app/health.sh"]
CMD ["erpc-server", "--require-config", "--config", "/app/erpc.yaml"]
