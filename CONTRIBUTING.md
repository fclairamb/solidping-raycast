# Development

```bash
npm install
npm run dev     # load the extension in Raycast
npm run lint
npm run build
```

`npm run test:api` exercises every API call of the extension against a real server:

```bash
SOLIDPING_URL=http://localhost:4000 SOLIDPING_TOKEN=pat_... npm run test:api
# SOLIDPING_WRITE=1 also creates checks and acknowledges/resolves an incident: test servers only
```

## Raycast Store copy

The Store builds the extension from `extensions/solidping/` in [raycast/extensions](https://github.com/raycast/extensions). `scripts/sync-store.sh <path-to-extensions/solidping>` copies this repository there, without what the Store does not want (this file, `LICENSE`, `scripts/`, the `tsx` dev dependency and the `test:api` script), and regenerates the lockfile.
