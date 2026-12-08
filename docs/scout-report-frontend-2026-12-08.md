# Frontend scout report — 2026-12-08

This dated audit describes the frontend working tree. The audit used static
inspection. App execution, builds, tests, and live API requests were outside its
scope. The backend repository, deployed revision, and server schemas are
<fill in>. The working tree contained existing edits to `package.json` and
`vite.config.js` at the time of inspection.

## Stack

React 18.3.1 and React DOM 18.3.1 run a JavaScript/JSX single-page PWA. Vite
5.4.21 builds it with @vitejs/plugin-react 4.7.0 and vite-plugin-pwa 0.20.5.
There is no TypeScript configuration, so TS strictness does not apply.
The app uses custom components and Tailwind CSS 3.4.19 with theme tokens
and shared classes in `src/index.css`. PostCSS 8.5.33 and Autoprefixer 10.7.0
support styling. Lucide React 0.441.0 provides icons and Recharts 2.15.4
provides charts. clsx 2.1.1 and tailwind-merge 2.6.2 are declared dependencies.
Forms use controlled inputs and component validation.

TanStack React Query 5.108.1 manages server state over browser fetch. The
above versions are package-lock resolutions. The manifest uses caret ranges.
The lockfile flags the Recharts 2.x branch as inactive and deprecates
transitive glob 7.2.3, inflight 1.0.6, and sourcemap-codec 1.4.8.
The README specifies `npm.cmd install`. Package scripts are
`dev`, `dev:local`, `dev:prod`, `build`, and `preview`. Test and lint
scripts are absent.

## Architecture

- `src/main.jsx` mounts Strict Mode and QueryClientProvider. Queries default
  to five minutes of freshness, 30 minutes of retention, one retry,
  reconnect refetching, and no focus refetch.
- `src/App.jsx` checks the session before mounting ToastProvider and AppShell.
  The auth store uses `useSyncExternalStore` and local storage under
  `fa.session`. Sign-out clears query state.
- `src/hooks/useRouter.jsx` implements hash routing with browser history and
  defaults unknown paths to `/home`. Routes are `/home`, `/alerts`,
  `/digest`, `/activity`, `/chat`, `/plan`, `/plan/budgets`, `/plan/items`,
  `/plan/goals`, `/plan/funds`, `/plan/projection`, `/settings`,
  `/settings/categories`, `/settings/rules`, `/settings/accounts`,
  `/settings/people`, and `/settings/data`. Auth screens are gate modes.
- `src/pages` renders screens. `src/components/common` provides loading,
  errors, transaction rows, and form controls. `home` contains dashboard
  cards and charts, `layout` contains navigation and modal chrome, and
  `modals` contains Quick Add, Edit Transaction, and Plan Item.
- `src/hooks/useQueries.js` maps user actions to domain API wrappers and
  invalidates related query keys so screens refetch. Plan saves may make
  two requests and invalidate on settlement. Chat and auth use API wrappers
  directly. Chat and receipt success invalidate the whole query cache.
- `src/utils` handles currency, categories, and dates. `public` contains
  PWA assets. `functions/api` contains the Pages proxy.

## HTTP transport

`src/api/client.js` supplies bearer auth when a token is available. Login,
registration, and forgot-password disable auth handling. An auth-enabled
401 triggers session expiry. Other failed requests use the JSON `error`
field where available. Successful 204 returns undefined. Every other success
is parsed as JSON. Default timeout is 45 seconds, with 15 for auth and
onboarding, 30 for transaction parsing, 60 for receipt upload, and 90 for chat.

The original Pages host, localhost, and 127.0.0.1 use `VITE_API_BASE_URL`
or a hardcoded Worker fallback. Vite localdev defaults to localhost:8787
without an explicit local override. Vite's relative /api dev proxy is
bypassed when the client uses an absolute base URL. Other browser hosts use
same-origin paths. The Pages catch-all forwards the method, path, query,
headers, and request body to a hardcoded Worker, sets upstream Origin and
Host, and relays the upstream status and body.

## API inventory

All paths below are under `/api`. There are 55 distinct method/path
combinations, including the export call in DataPage. These are frontend
reads and writes. Server-required fields, validation, and complete schemas
are <fill in>. “Ignored” means the caller reads no success fields.

| Wrapper or caller | Method and path | Request | Response read by the frontend |
|---|---|---|---|
| auth.js | POST /auth/login | email, password | token, expires_at, user (email, onboarding_completed) |
| auth.js | POST /auth/register | email, password | token, expires_at, user, or message on the verification branch |
| auth.js | POST /auth/forgot-password | email | message |
| auth.js | GET /auth/me | No body | Optional user |
| auth.js | POST /onboarding/init | Empty JSON object from current callers | Ignored |
| chat.js | POST /chat | message, history of {role, content} | reply, then message, then generic fallback |
| chat.js | POST /upload | Multipart receipt | Optional transaction with merchant, amount, category, date |
| transactions.js | GET /transactions | Optional query limit, offset, category, from, to, kind, q, person | transactions, total_count, summary |
| transactions.js | POST /transactions | kind, amount, merchant, category, date, notes, from_account_id, to_account_id, person, person_mode | Top-level id for Undo |
| transactions.js | PATCH /transactions/:id | kind, amount, merchant, category, date, notes | Forwarded to an optional callback with no active field consumer found |
| transactions.js | DELETE /transactions/:id | No body | Ignored |
| transactions.js | POST /transactions/undo-delete | No body | Ignored |
| transactions.js | POST /transactions/parse | text | Top-level amount, merchant, category, date, kind |
| transactions.js | GET /actuals | Optional month query | month, budgets |
| budgets.js | GET /budgets | No body | budgets with id, category, monthly_limit |
| budgets.js | POST /budgets | category, monthly_limit | Ignored |
| budgets.js | DELETE /budgets/:category | No body | Ignored |
| categories.js | GET /categories | No body | categories. Settings accepts strings or objects with name. Other screens read name on objects. |
| categories.js | POST /categories | name | Ignored |
| categories.js | PATCH /categories/:name | name, optional merge: true | Ignored |
| categories.js | DELETE /categories/:name | reassign_to in JSON body | Ignored |
| categories.js | GET /categories/:name/impact | No body | Unused |
| rules.js | GET /rules | No body | rules with id, merchant_pattern, category |
| rules.js | POST /rules | merchant_pattern, category | Ignored |
| rules.js | PUT /rules/:id | Pass-through JSON | Unused |
| rules.js | DELETE /rules/:id | No body | Ignored |
| rules.js | POST /rules/apply | scope, dry_run, optional only with merchant_pattern and category | changed, matched |
| accounts.js | GET /accounts | No body | accounts with id, name, type, current_balance |
| accounts.js | POST /accounts | name, type, current_balance | Ignored |
| accounts.js | PATCH /accounts/:id | Pass-through JSON patch | Unused |
| accounts.js | DELETE /accounts/:id | No body | Ignored |
| people.js | GET /people | No body | people with name, balance |
| people.js | POST /people | name | Ignored |
| people.js | PATCH /people/:name | Pass-through JSON patch | Unused |
| people.js | DELETE /people/:name | confirm=true query from the UI | Ignored |
| buckets.js | GET /buckets | No body | buckets with id, name, description, current_balance, monthly_contribution |
| buckets.js | POST /buckets | name, monthly_contribution, optional description | Ignored |
| buckets.js | DELETE /buckets/:name | confirm=true query | Ignored |
| goals.js | GET /goals | No body | goals with configuration, progress and estimate fields |
| goals.js | POST /goals | Create and edit both use the goal object below | Ignored |
| goals.js | DELETE /goals/:name | No body | Ignored |
| plan.js | GET /assumptions | No body | items with key, plan fields, escalation, adjustments |
| plan.js | POST /assumptions | Plan item | Top-level key for follow-up escalation |
| plan.js | PATCH /assumptions/:key | Plan item or partial linkage update | Top-level key for follow-up escalation |
| plan.js | DELETE /assumptions/:key | No body | Optional removed.escalation_rules and removed.adjustments |
| plan.js | PUT /assumptions/:key/escalation | escalation_pct as fraction, trigger_month | Ignored |
| plan.js | DELETE /assumptions/:key/escalation | No body | Ignored |
| plan.js | GET /projections | months and start query. Hook defaults to 12 and current month. | projections, funds |
| plan.js | POST /import-csv | Multipart file | inserted, skipped, errors with row and reason |
| alerts.js | GET /alerts | No body | alerts with id, severity, title, detail. Badge uses counts.critical and counts.total. |
| alerts.js | POST /alerts/:id/dismiss | No body | Ignored |
| digests.js | GET /digests | limit=8 by default | digests, detailed below |
| digests.js | POST /digests/generate | No body | Ignored |
| digests.js | POST /digests/:id/read | No body | Ignored |
| DataPage.jsx | GET /export | No body | Entire parsed JSON serialized as a backup download. No named fields read. |

Transaction rows use id, kind, amount, merchant, category, date, notes,
and person. Summary uses total_amount, income_total, by_category, and
by_person with spent_for and repaid per person. Missing total_count falls
back to the returned row count. Actuals budget rows use category,
categories, items (including label), limit, spent, pct, status, pace,
tracked, and source.

Goal writes use name, target_amount, horizon, and optional target_date,
description, bucket_name, monthly_contribution, contribution_assumption_key,
and after_goal. Edits can send empty strings to clear the last two links.
Goal displays also use status, progress_pct, progress_amount,
required_monthly, planned_monthly, shortfall, estimated_completion_month,
estimate_beyond_window, estimated_start_month, estimate_source,
contribution_item.label, and funds_assumption_key.

Plan items use label, value, assumption_type, is_recurring, start_month,
end_month, category, into_bucket, paid_from_bucket, and spend_categories.
Month form inputs are sent as YYYY-MM-01. Recurring non-reference items
send monthly or yearly recurrence, or a custom repeat_every_months.
Funds and Budgets use partial updates for individual linkage fields.

Projection month rows use month, income, costs, spending, net, cash_balance,
fund_saved, funds_net, funds_total, line_items, and funds. Line items use
key, label, type, category, spend_categories, base_value, escalated_value,
final_value, adjustment_applied, fund_paid, into_bucket, and funding
metadata. Month fund rows use name, balance, net, and shortfall. Top-level
fund entries are matched by name. Their months use month, balance, paid,
saved, and shortfall. first_shortfall uses month, short_by, and items.

DigestPage reads id, unread, title, created_at, content or summary, and
highlights. Home reads period_start, period_end, read_at, and
payload.spend.total, change_pct, and change_amount on the first digest.

## Migration and follow-up findings

- Chat sends local history with the next message. It excludes the welcome
  message and includes earlier client-generated errors and receipt messages
  present in state. It expects a single JSON response and has no handling
  for streaming, thread IDs, graph checkpoints, or interrupts. The
  “I processed that.” fallback can hide a response-envelope mismatch.
- Receipt upload expects a nested transaction. Quick Add parsing expects
  flat fields and fills an editable form. Saving is a separate request.
- Four wrappers have no active screen callers. The frontend is the only
  consumer, as confirmed by the project owner. The unused rules preview
  hook calls the active POST /api/rules/apply endpoint with dry_run: true.
- Export was omitted from the original inventory because the page calls the
  shared client directly. It is included in the count and table above.
- Activity subtracts person amounts and Projection sums currency values in
  JavaScript. Backend amount precision and authoritative totals are <fill in>.
