# syntax=docker/dockerfile:1
# Public demonstration of Soaig: a gateway, its control plane, their database and a
# sample API in one container, that visitors can only read. See README.md.
# demo.sh replaces these two by images made from the sources of soaig-core.
FROM ltoinel/soaig-gateway:0.11.0@sha256:2ea2e256c16445893068259c75c112c61e18f75683069f8cbe48c493a1674477 AS gateway
FROM ltoinel/soaig-control-plane:0.11.0@sha256:141ec78d0ee07e9d6035ebad407d5244332b34b30303bf912031ffa9eb116422 AS control-plane

# Written by tools/update-catalog.sh, with the plugins that the gateway does not hold.
FROM scratch AS catalog
ADD --chmod=644 --checksum=sha256:f58d61a089abce1e1d0d7ca4fac25bb35517017b8aa6eef6a048dbd43c968e40 \
  https://raw.githubusercontent.com/soaig-org/soaig-marketplace/c0af60203a5a73468ac4bc9681f57dfe3ab29fca/marketplace.json /
FROM scratch AS plugins-any
ADD --unpack=true --checksum=sha256:4380e0953a376ef35094fab2fc2a666ca03be04fe5207f1f6cff34c36e8641c9 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/ban-0.1.1/ban-0.1.1-any.tar.gz /
ADD --unpack=true --checksum=sha256:09a9b11db15da30d5337f2d157cbe5d7b69f4a94a14e2d3c4519971814d8e608 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/llm-proxy-0.2.4/llm-proxy-0.2.4-any.tar.gz /
ADD --unpack=true --checksum=sha256:a58bc47bc2444e973c9f1eefac48eece2a5ea12b1e36994209f9c92e66113d6e \
  https://github.com/soaig-org/soaig-marketplace/releases/download/mcp-0.1.2/mcp-0.1.2-any.tar.gz /
ADD --unpack=true --checksum=sha256:e938abde6c3998ced0471adbff317a31126b535d2d4ac86f815f602b52824328 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/token-budget-0.2.3/token-budget-0.2.3-any.tar.gz /
FROM plugins-any AS plugins-amd64
ADD --unpack=true --checksum=sha256:f2b26dcbf52bd603f88883b873866d74ce9715d4579141eb66671880873c0985 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/geoip-0.3.0/geoip-0.3.0-linux-amd64.tar.gz /
ADD --unpack=true --checksum=sha256:b1539372a22df133f47d7458b007fb1525512c55e97f4e991e520cd7426e1de6 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/waf-0.3.0/waf-0.3.0-linux-amd64.tar.gz /
FROM plugins-any AS plugins-arm64
ADD --unpack=true --checksum=sha256:f2b26dcbf52bd603f88883b873866d74ce9715d4579141eb66671880873c0985 \
  https://github.com/soaig-org/soaig-marketplace/releases/download/geoip-0.3.0/geoip-0.3.0-linux-arm64.tar.gz /
ADD --unpack=true --checksum=sha256:3d77ea6b44238c33d9577b57860624e24b342f35b5d91d5c02a4ce4a9756b20a \
  https://github.com/soaig-org/soaig-marketplace/releases/download/waf-0.3.0/waf-0.3.0-linux-arm64.tar.gz /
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
