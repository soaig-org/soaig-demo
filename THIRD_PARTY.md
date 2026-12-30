# Third parties

The image of the demonstration holds:

- [Soaig](https://github.com/soaig-org/soaig-core), whose [own list](https://github.com/soaig-org/soaig-core/blob/main/THIRD_PARTY.md) names what it is made of;
- plugins of the [marketplace](https://github.com/soaig-org/soaig-marketplace), which bring the texts of their licenses in `/etc/soaig/plugins`;
- [PostgreSQL](https://www.postgresql.org), under the PostgreSQL license;
- the Alpine packages below, that come with the [image of PostgreSQL](https://hub.docker.com/_/postgres).

`tools/licenses.sh` writes this file.

| Alpine package | License |
| --- | --- |
| alpine-baselayout | GPL-2.0-only |
| alpine-baselayout-data | GPL-2.0-only |
| alpine-keys | MIT |
| alpine-release | MIT |
| apk-tools | GPL-2.0-only |
| bash | GPL-3.0-or-later |
| brotli-libs | MIT |
| busybox | GPL-2.0-only |
| busybox-binsh | GPL-2.0-only |
| c-ares | MIT |
| ca-certificates-bundle | MPL-2.0 AND MIT |
| gdbm | GPL-3.0-or-later |
| icu-data-full | ICU |
| icu-libs | ICU |
| keyutils-libs | GPL-2.0-or-later AND LGPL-2.0-or-later |
| krb5-conf | MIT |
| krb5-libs | MIT |
| libapk | GPL-2.0-only |
| libcom_err | GPL-2.0-or-later AND LGPL-2.0-or-later AND BSD-3-Clause AND MIT |
| libcrypto3 | Apache-2.0 |
| libcurl | curl |
| libedit | BSD-3-Clause |
| libffi | MIT |
| libgcc | GPL-2.0-or-later AND LGPL-2.1-or-later |
| libidn2 | GPL-2.0-or-later OR LGPL-3.0-or-later |
| libldap | OLDAP-2.8 |
| libncursesw | X11 |
| libpsl | MIT |
| libsasl | BSD-3-Clause-Attribution AND BSD-4-Clause |
| libssl3 | Apache-2.0 |
| libstdc++ | GPL-2.0-or-later AND LGPL-2.1-or-later |
| libunistring | GPL-2.0-or-later OR LGPL-3.0-or-later |
| liburing | LGPL-2.1-or-later OR MIT |
| libuuid | BSD-3-Clause |
| libverto | MIT |
| libxml2 | MIT |
| libxslt | X11 |
| llvm22-libs | Apache-2.0 |
| lz4-libs | BSD-2-Clause AND GPL-2.0-or-later |
| musl | MIT |
| musl-utils | MIT AND BSD-2-Clause AND GPL-2.0-or-later |
| ncurses-terminfo-base | X11 |
| nghttp2-libs | MIT |
| nss_wrapper | BSD-3-Clause |
| readline | GPL-3.0-or-later |
| scanelf | GPL-2.0-only |
| ssl_client | GPL-2.0-only |
| tzdata | Public-Domain |
| xz-libs | GPL-2.0-or-later AND 0BSD AND Public-Domain AND LGPL-2.1-or-later |
| zlib | Zlib |
| zstd | BSD-3-Clause OR GPL-2.0-or-later |
| zstd-libs | BSD-3-Clause OR GPL-2.0-or-later |
