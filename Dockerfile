# syntax=docker/dockerfile:1
# Public demonstration of Soaig: a gateway, its control plane, their database and a
# sample API in one container, that visitors can only read. See README.md.
# demo.sh replaces these two by images made from the sources of soaig-core.
FROM ghcr.io/soaig-org/soaig-gateway:0.12.0@sha256:98941a62b212b808c4dbaeb03ca1a04410b2539fe30af79d844a475afdaeedcb AS gateway
FROM ghcr.io/soaig-org/soaig-control-plane:0.12.0@sha256:604ea83eecbdf1320612820cbd0ff464276bdf0926c6d272022b4612cf84c681 AS control-plane

# Written by tools/update-catalog.sh, with the plugins that the gateway does not hold.
FROM scratch AS catalog
ADD --chmod=644 --checksum=sha256:9b12b648a3c416016e27b1e0947e2f4023bc6e735243b9517ea10154c547c01f \
  https://raw.githubusercontent.com/soaig-org/soaig-marketplace/c4075fbfb97942c55ed95d6177b2ee91ec465ebf/marketplace.json /
FROM scratch AS plugins-any
ADD --unpack=true --checksum=sha256:f5561825b8ee7f0924d153c0c9188a6c9371b938aaf53b2e7eaaa0b6b53149a4 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/ban-0.1.2/ban-0.1.2-any.tar.gz /
ADD --unpack=true --checksum=sha256:2cfe52931fc20858a3cf76511274570e9bce6c72c00b5f3b7d3e4f1f9a3a1dc7 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/llm-proxy-0.2.5/llm-proxy-0.2.5-any.tar.gz /
ADD --unpack=true --checksum=sha256:91f0aaf459decc3372b41eeb4964ac3744d0fdfbe4eda8e4595270b975c388e0 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/mcp-0.1.3/mcp-0.1.3-any.tar.gz /
ADD --unpack=true --checksum=sha256:86aa8636d7ffd1c6610677fad6f05e48242c7e9b729d2db3ae99fda323d6dc86 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/token-budget-0.2.4/token-budget-0.2.4-any.tar.gz /
FROM plugins-any AS plugins-amd64
ADD --unpack=true --checksum=sha256:89714a85ca889eb819d5c319a4950f34df3c2307fc1abfbd9bc1812786266b07 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/geoip-0.3.1/geoip-0.3.1-linux-amd64.tar.gz /
ADD --unpack=true --checksum=sha256:004010d5d8158a63e54e339351c9873b8f461721e200bf09e6537a43644422f2 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/waf-0.3.1/waf-0.3.1-linux-amd64.tar.gz /
FROM plugins-any AS plugins-arm64
ADD --unpack=true --checksum=sha256:89714a85ca889eb819d5c319a4950f34df3c2307fc1abfbd9bc1812786266b07 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/geoip-0.3.1/geoip-0.3.1-linux-arm64.tar.gz /
ADD --unpack=true --checksum=sha256:03af0dc2fecbbd1e0bc000dbdfcfa35782048926f9b72da446145625c8099aa0 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/waf-0.3.1/waf-0.3.1-linux-arm64.tar.gz /
# End of what it writes.
FROM plugins-${TARGETARCH} AS plugins

# The same Alpine as the gateway, whose programs run here as they are.
FROM postgres:19-alpine@sha256:6b82e2d3451fb17269ec8993e3aaad8e02f8d729c8c207a0a3cb83a3e938b6b8
COPY --from=gateway /usr/local/openresty /usr/local/openresty
# The folder, not its files: soaigctl is a link.
COPY --from=gateway /usr/local/bin /usr/local/bin
COPY --from=gateway /opt/soaig /opt/soaig
COPY --from=control-plane /usr/local/bin/soaig-control-plane /usr/local/bin/
COPY --from=control-plane /usr/share/soaig /usr/share/soaig
COPY --from=gateway /usr/share/licenses/soaig /usr/share/licenses/soaig-gateway
COPY --from=control-plane /usr/share/licenses/soaig /usr/share/licenses/soaig-control-plane
COPY licenses/postgresql.txt /usr/share/licenses/postgresql/COPYRIGHT
COPY image /opt/demo
# The catalog that visitors look at, without the packages: nothing can be installed from it.
COPY --from=catalog --chmod=755 / /opt/demo/marketplace
COPY --from=plugins / /etc/soaig/plugins
# The corrections of Alpine since this version of PostgreSQL. Nothing uses gosu here.
RUN apk upgrade --no-cache && rm /usr/local/bin/gosu
# initdb refuses a user without a name.
RUN adduser -D -H -u 65532 -s /sbin/nologin soaig
ENV PATH=/usr/local/openresty/bin:$PATH
USER 65532:65532
EXPOSE 8080
STOPSIGNAL SIGTERM
HEALTHCHECK --interval=10s --timeout=3s --start-period=60s --start-interval=1s \
  CMD wget -qO /dev/null http://127.0.0.1:8080/healthz || exit 1
ENTRYPOINT ["/opt/demo/start.sh"]
