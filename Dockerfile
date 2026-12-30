# syntax=docker/dockerfile:1
# Public demonstration of Soaig: a gateway, its control plane, their database and a
# sample API in one container, that visitors can only read. See README.md.
# demo.sh replaces these two by images made from the sources of soaig-core.
FROM ltoinel/soaig-gateway:0.11.0@sha256:2ea2e256c16445893068259c75c112c61e18f75683069f8cbe48c493a1674477 AS gateway
FROM ltoinel/soaig-control-plane:0.11.0@sha256:141ec78d0ee07e9d6035ebad407d5244332b34b30303bf912031ffa9eb116422 AS control-plane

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
# The catalog that visitors look at, without the packages: nothing can be installed from
# it. tools/update-catalog.sh writes these lines.
ADD --chmod=755 --checksum=sha256:ba3969465b2cb66b50ca515d1e22dfcc8a6ecbd5d7eef16f2f8bf3330403ffb2 \
  https://raw.githubusercontent.com/soaig-org/soaig-marketplace/cc3a3d4d035836fc2e2bb36ef863d78be74b7b2f/marketplace.json \
  /opt/demo/marketplace/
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
