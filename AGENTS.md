# Soaig demo, instructions for coding agents

The public demonstration of [Soaig](https://github.com/soaig-org/soaig-core), online on [demo.soaig.org](https://demo.soaig.org/): a gateway, its control plane, their database and a sample API in one image, that visitors can only read. The gateway and the control plane come from the published images of soaig-core, never from a copy of its code.

## Structure

| Path | Role |
| --- | --- |
| `Dockerfile` | The image. Names the version of Soaig, the catalog of the marketplace and the plugins that come from it |
| `image/` | What the image adds, in `/opt/demo`: start, front door (`nginx.conf`, `visitors.lua`), sample API, traffic, configuration of the two workspaces |
| `image/site/` | Home page, in English and in French |
| `compose.yaml`, `compose.behind-proxy.yaml` | The demonstration on a server |
| `tests/` | What a visitor can do, in Go |
| `demo.sh` | Builds the image, starts it, runs the tests |
| `tools/` | `update-catalog.sh`, `licenses.sh` (writes `THIRD_PARTY.md`), `version.sh`, `image-size.sh`, checks of the names of branches and commits |
| `.github/workflows/` | `ci.yml` tests, and publishes when it is started by hand on `main`. `daily.yml` tests with the `main` of soaig-core and scans the published image |

## Commands

```bash
./demo.sh                                  # http://localhost:8080
./demo.sh test                             # needs Docker only
SOAIG_CORE=../soaig-core ./demo.sh test    # with the sources of soaig-core
luacheck image
shellcheck demo.sh image/*.sh tools/*.sh
```

## Rules of this repository

- Visitors only read. What a visitor sends never reaches another one: no real address, no text of a request. A new text in the portal that comes from the clients needs a check in `tests/`.
- The demonstration sends no traffic by itself, and the browser never chooses what is sent.
- No secret in the image: each start makes new ones. The keys of `image/*.yaml` only open the sample API.
- A plugin that the image of the gateway does not hold comes from the marketplace, when the image is built: add its name in `tools/update-catalog.sh`, and run it.
- The image is published as `ghcr.io/soaig-org/soaig-demo`, with the tag `latest` that a demonstration online follows. The versions before 0.12.0 are `ltoinel/soaig-demo`, on Docker Hub.
- The English and the French home pages change together.
- `image/site/session.js` writes where the portal keeps its session, `soaig.session`, and `soaig.token` before 0.13: it changes with soaig-portal.

## Rules of every Soaig repository

- **Commits** follow [Conventional Commits](https://www.conventionalcommits.org/): `type: subject` or `type(scope): subject`, 72 characters at most. Types: feat, fix, docs, test, refactor, perf, build, ci, chore. One subject for each commit.
- **Branches**: `main` only changes through a pull request whose checks pass. Never force push to it.
- **One issue for each branch**: open an issue in the repository first, or take an open one, then name the branch `type/issue-description`, with the types of the commits, in lowercase: `feat/123-short-description`. A name given by a tool, such as `claude/…`, is not one: create the right branch before the first push. The pull request says `Closes #123`. A change in several repositories has an issue and a branch in each.
- **Hooks**: run `lefthook install` once. Do not bypass them with `--no-verify`.
- **Clean code**: small functions with one purpose, names that explain, no dead code. A comment says why, not what.
- **Tests** come with the code, and a bug fix comes with a test that fails without it.
- **Original work**: never start from the code, the schemas or the documentation of a competing product. Start from the need, from a standard or from the documentation of the tools that we use. A table or an algorithm that comes from a standard names it in a comment.
- **Minimalism**: prefer less code, and add a dependency only when there is no reasonable way without it.
- **Security**: never commit a secret, not even for tests. Certificates and development tokens are generated on the machine, and [gitleaks](https://github.com/gitleaks/gitleaks) checks every commit. GitHub Actions are pinned by commit SHA, with the smallest permissions.
- **Documentation** is in simple English, changes with the code, and never announces what does not exist or a number that was not measured.
- **License**: Apache 2.0. Do not add code under an incompatible one.
