FROM alpine:3.20

ARG FIVEM_NUM=180
ARG FIVEM_URL=https://cfx-downloads.akamaized.net/prod/01a23d61-bf20-7f03-9e02-fb49ee486e16/cfx-server_linux_x64.tar.xz
ARG FIVEM_SHA256=0f188fc199197a003cbe92500ee7c45190a8ad8425100ac5f16f4b255d1e3cce

RUN apk add --no-cache bash curl xz

RUN addgroup -S fivem && adduser -S -G fivem -h /server fivem

WORKDIR /server

RUN curl -fsSL --retry 3 --retry-delay 2 "$FIVEM_URL" -o cfx-server.tar.xz \
    && if [ -n "$FIVEM_SHA256" ]; then echo "$FIVEM_SHA256  cfx-server.tar.xz" | sha256sum -c -; fi \
    && tar -xf cfx-server.tar.xz \
    && rm cfx-server.tar.xz \
    && chmod +x run.sh \
    && chown -R fivem:fivem /server

COPY --chown=fivem:fivem fivem-data/server.cfg.template /opt/cfx-server-data/
COPY --chown=fivem:fivem config/entrypoint /usr/bin/entrypoint
RUN chmod +x /usr/bin/entrypoint \
    && sed -i 's/\r$//' /usr/bin/entrypoint

RUN mkdir -p /fivem-data \
    && ln -s /fivem-data/resources /server/resources \
    && ln -s /fivem-data/data /server/data \
    && chown -R fivem:fivem /fivem-data

LABEL org.opencontainers.image.title="FiveM Server (GTA Enhanced)" \
      org.opencontainers.image.description="FiveM dedicated server for GTA Enhanced" \
      org.opencontainers.image.version="${FIVEM_NUM}" \
      org.opencontainers.image.source="https://github.com/skriptzip/docker_fivemenhanced"

USER fivem

EXPOSE 30120/tcp
EXPOSE 30120/udp

HEALTHCHECK --interval=30s --timeout=5s --start-period=2m --retries=3 \
    CMD wget -qO- http://127.0.0.1:30120/info.json > /dev/null || exit 1

ENTRYPOINT ["/usr/bin/entrypoint"]
