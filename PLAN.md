# Frontend plan

(B) requires backend input or implementation.

## Now

- [x] Record the omitted `GET /api/export` call in the dated scout report.
- [ ] (B) Obtain backend-owned chat request and response examples, including
  the error envelope. Contract source and deployed revision are <fill in>.

## Chat contract

- [ ] Replace the “I processed that.” fallback with a clear error for a
  missing, blank, or non-string reply. Preserve the legacy `message` alias
  while its compatibility status is <fill in>.
- [ ] Exclude client-generated errors and receipt upload status messages
  from outgoing chat history.
- [ ] (B) Verify the same chat request and JSON `reply` against the current
  backend and the LangGraph implementation. Cover an existing client that
  sends only `message` and `history`.
- [ ] (B) Confirm which data chat and receipt upload can change. Replace
  whole-cache invalidation with targeted query groups once that scope is known.

## API hygiene

- [ ] Move `GET /api/export` from DataPage into a domain API wrapper.
  Preserve the JSON backup download.
- [ ] Normalize category entries at the API boundary so screens consume
  one shape. Cover both strings and objects with `name`, which the current
  Categories screen accepts. Canonical backend shape is <fill in>.
- [ ] Configure the Pages proxy upstream through deployment settings.
  Check forwarding of the path, query, bearer header, and multipart body.
  Deployment setting and environment mapping are <fill in>.
- [ ] Ask before changing Vite configuration, then address the hardcoded
  Worker fallbacks in the browser client and Vite config together.
- [ ] Confirm removal scope for the four unused endpoint wrappers and their
  hooks. Remove unused imports as part of any approved cleanup.
- [ ] (B) Check backend route definitions before retiring the unused category
  impact, rule update, account update, and person update endpoints.
- [ ] Review removal of the unused rules preview hook. Preserve the active
  `POST /api/rules/apply` calls.

## Quality

- [ ] After moving export into a wrapper, propose a dependency-free
  `npm run lint` check for browser HTTP boundaries. Flag browser `fetch`
  outside `src/api/client.js` and direct `apiFetch` calls in pages and
  components. The server-side Pages proxy uses its own `fetch`.
  Ask before adding the script to `package.json`.
- [ ] (B) Inventory browser-side money calculations, starting with Activity
  and Projection. Confirm the amount representation and which totals the
  backend can supply before replacing those calculations.

## Later

- [ ] Scope a Recharts 3 migration and identify charts that need verification.
  Ask before changing package or lock files.
