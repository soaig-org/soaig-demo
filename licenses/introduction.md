# Third parties

The image of the demonstration holds:

- [Soaig](https://github.com/soaig-org/soaig-core), whose [own list](https://github.com/soaig-org/soaig-core/blob/main/THIRD_PARTY.md) names what it is made of;
- plugins of the [marketplace](https://github.com/soaig-org/soaig-marketplace), which bring the texts of their licenses in `/etc/soaig/plugins`;
- [PostgreSQL](https://www.postgresql.org), under the PostgreSQL license;
- the Alpine packages below, that come with the [image of PostgreSQL](https://hub.docker.com/_/postgres).

`tools/licenses.sh` writes this file.
