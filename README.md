<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/soaig-org/.github/main/assets/soaig-logo-dark.svg">
    <img src="https://raw.githubusercontent.com/soaig-org/.github/main/assets/soaig-logo.svg" width="120" alt="Soaig">
  </picture>
</p>

# soaig-demo

[![Product: Soaig](https://img.shields.io/badge/product-Soaig-1B1F3B)](https://soaig.org)
[![CI](https://github.com/soaig-org/soaig-demo/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/soaig-org/soaig-demo/actions/workflows/ci.yml?query=branch%3Amain)

The public demonstration of [Soaig](https://github.com/soaig-org/soaig-core), the minimalist API Gateway + APP Gateway + AI Gateway + WAF. One image holds a gateway, its control plane, their database and a sample API, for people who want to see Soaig before they install it. They can read everything and change nothing. It is online on [demo.soaig.org](https://demo.soaig.org/).

## Try it

Docker is the only requirement.

```bash
./demo.sh         # builds the image, then http://localhost:8080
./demo.sh test    # checks what a visitor can do
```

The home page gives visitors a button that opens the portal in another tab, plays the clients of the bookshop until it is closed, and gives three things to try: call the API with a key, attack it, connect an AI agent to it. The key of the visitors opens nothing else:

```bash
curl -H 'X-API-Key: demo-key-do-not-use-in-production' http://localhost:8080/books/3
```

## What visitors find

| Part | Content |
| --- | --- |
| Workspace `default` | A bookshop: keys, groups, quotas, two servers for the books behind an upstream, and a firewall with bans. See [`bookshop.yaml`](image/bookshop.yaml) |
| Workspace `assistant` | A false model with a token budget for each person, and the catalog as MCP tools. See [`assistant.yaml`](image/assistant.yaml) |
| Marketplace | The catalog of the plugins, as it was when the image was built. Nobody can install one |
| Traffic | Random requests, attacks included, that the home page asks for while a visitor keeps it open. See [`traffic.lua`](image/traffic.lua). The demonstration sends nothing by itself |

## What protects it

- [`nginx.conf`](image/nginx.conf) is the only way in. It refuses everything but reading, with a limit of requests for each visitor. Behind it, the visitors are the user `demo`, with the role `viewer`: the control plane refuses the writes too.
- Every secret is new at each start. No page shows one, and the token of the administrator is lost once the demonstration is ready. The API keys in this repository open nothing else.
- What a visitor writes does not reach the other ones: the portal shows neither their real address, replaced by one of 198.18.0.0/15, nor any text of their requests.
- The clients that the home page plays are invented, and the browser cannot choose what they send. The attackers have addresses kept for documentation, so nobody is banned for them. A visitor gets 2 of these requests each second, and all of them together 10.
- The container runs without any right, on a read-only disk, with limits of memory and processes. In [`compose.yaml`](compose.yaml), it has no way out to the internet and starts again as new every day.

## Put it online

The demonstration needs Docker 28 or a later version. Its image, `ltoinel/soaig-demo`, is on Docker Hub from the version 0.9.0, for amd64 and arm64. [Caddy](https://caddyserver.com) stands in front of it.

Send the name to your server in the DNS, and keep the demonstration away from the rest of your network: only the ports below lead to it. Copy [`compose.yaml`](compose.yaml) on it, and nothing else of this repository.

When the ports 80 and 443 of the server are free and open to the internet, Caddy gets the certificate by itself:

```bash
DEMO_DOMAIN=demo.example.com docker compose up --detach
```

When another proxy already holds them, copy [`compose.behind-proxy.yaml`](compose.behind-proxy.yaml) too. Your proxy keeps the certificate and sends the name to `http://127.0.0.1:8080`, with the address of the visitor in `X-Forwarded-For`:

```bash
DEMO_DOMAIN=:80 docker compose -f compose.yaml -f compose.behind-proxy.yaml up --detach
```

`DEMO_LISTEN` changes this address. If the proxy runs on another machine, give the private address of the server, such as `DEMO_LISTEN=192.168.1.20:8080`.

To update, run the same command with `--pull always`.

Elsewhere, any host that runs one container works: the image listens on port 8080 and stores nothing.

| Variable | Default | Meaning |
| --- | --- | --- |
| `DEMO_TRUSTED_PROXIES` | | Addresses of the proxy in front, whose `X-Forwarded-For` is believed. Without it, all the visitors behind a proxy share one limit |
| `DEMO_LIFETIME` | | Time before the container stops, such as `1d`. Docker then starts it again, with a policy such as `--restart always` |

## Work on it

`SOAIG_CORE` takes the gateway and the control plane from the sources of [soaig-core](https://github.com/soaig-org/soaig-core), to try a change that is not published yet:

```bash
SOAIG_CORE=../soaig-core ./demo.sh test
```

Every day, [`daily.yml`](.github/workflows/daily.yml) does the same with the branch `main` of soaig-core, and looks for vulnerabilities in the published image. It opens an issue when something fails.

The checks run in CI. To run them before each commit and push too, install [lefthook](https://github.com/evilmartians/lefthook), then `lefthook install`. It uses `gitleaks`, `luacheck` and `shellcheck` when they are on your machine.

### Follow a new version of Soaig

1. Dependabot opens a pull request that puts the new version in the [`Dockerfile`](Dockerfile).
2. Run `tools/update-catalog.sh`. It puts there the last catalog of the marketplace, and the last version of the plugins that the demonstration takes from it: without access to the internet, it cannot install them when it starts. Run `tools/licenses.sh` too if the image of PostgreSQL changed.
3. Merge, then start the workflow [`CI`](.github/workflows/ci.yml) on `main`. It tests the image, waits for an approval, then publishes the very image that it tested, with the version of Soaig and `latest`, and signs it.

A correction of the demonstration alone is published the same way: it replaces the image of the same version.

## License

[Apache 2.0](LICENSE). [`THIRD_PARTY.md`](THIRD_PARTY.md) lists what the image adds to Soaig.
