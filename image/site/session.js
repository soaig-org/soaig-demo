// Opens the portal without its sign in page: every visitor is the same user, and the
// front door replaces this token.
// Where the portal keeps its session: src/api/session.tsx in soaig-portal. The token is for
// the portal of 0.12 and before, the key for the next ones.
for (const name of ["soaig.token", "soaig.session"])
  if (!sessionStorage.getItem(name)) sessionStorage.setItem(name, "demo");
