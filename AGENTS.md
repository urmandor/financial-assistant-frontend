# Project guidance

This is the React frontend for an AI-assisted budgeting app. It uses React 18,
Vite, JavaScript and JSX, Tailwind CSS, TanStack Query, Recharts, and a custom
hash router. The backend lives in a separate repository.

## Commands

- Install — `npm.cmd install` (documented in README).
- Develop — `npm.cmd run dev`.
- Develop against a local backend — `npm.cmd run dev:local`.
- Develop in production mode — `npm.cmd run dev:prod`.
- Build — `npm.cmd run build`.
- Preview the build — `npm.cmd run preview`.
- Test — <fill in>. There is no `test` script in `package.json`.
- Lint — <fill in>. There is no `lint` script in `package.json`.

## Structure

- `src/` — app entry, auth gate, and shared CSS.
- `src/pages/` — screens and screen-level interactions.
- `src/components/` — shared UI, app shell, dashboard cards, and modals.
- `src/hooks/` — query and mutation hooks, auth, routing, and toasts.
- `src/api/` — shared HTTP client and domain API wrappers.
- `src/utils/` — currency, date, and category helpers.
- `functions/api/` — Cloudflare Pages proxy.
- `public/` — static assets and PWA icons.
- `docs/` — audits, decisions, numbered reports, and task checklists.

## API and chat

- Route all browser HTTP through domain wrappers in `src/api/` that call
  `src/api/client.js`. Keep direct `fetch` out of pages and components.
- The backend owns the API contract. Configure backend URLs through the
  environment or deployment configuration. Never hardcode backend URLs.
- Keep `POST /api/chat` (`/chat` under the API prefix) compatible during the
  LangGraph migration. Send `{message, history}` and accept `{reply}`.
  History entries are `{role, content}`. New fields must be additive and
  optional for existing clients. Keep LangGraph internals in the backend.

## Money and security

- The frontend collects and displays amounts. The backend owns budget math
  and authoritative totals. Do not perform floating-point money arithmetic.
- Use structured backend fields for financial figures. AI-generated text
  is never the source of numbers.
- Keep secrets out of client code and `VITE_` variables.
- Never log tokens or financial data. Render model output as text.

## Working agreement

- Keep changes small and propose a plan before non-trivial work.
- Ask before adding dependencies or editing `package.json`, `vite.config.js`,
  or lockfiles.
- State backend assumptions explicitly and verify them before relying on them.
- Verify each feature in a browser while signed in to a test account unless
  the user explicitly asks to skip it. Exercise the normal user flow and
  record the result or any blocker in the version report.
- For each completed version, add the next snapshot in `docs/reports/`,
  update its index and the relevant `docs/tasks/` checklist, and keep
  earlier snapshots. Report checks, migrations, deployment, and open items.
