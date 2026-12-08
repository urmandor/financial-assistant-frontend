# Dev chat smoke checks

Target the dev Worker at `https://financial-assistant-backend-dev.menuvis.workers.dev`.
Use the dedicated test account and the greeting below to exercise chat without
asking it to change financial data.

## Credential

The test email and password live in Windows Credential Manager under
**Windows Credentials → Generic Credentials → FinancialAssistantDevSmokeTest**.
The credential is available to the Windows account that saved it. The smoke
script reads it through the Windows Credential Manager API and keeps it in
process memory.

Check that the entry exists with
`cmdkey.exe /list:FinancialAssistantDevSmokeTest`. This lists metadata only.
Use Credential Manager to add or update the generic entry after a password
rotation, or to set up another workstation with the provisioned account.
Keep credentials out of Git, reports, command arguments, and `VITE_` settings.

## Deployed backend API check

From the frontend repository root, run in Windows PowerShell:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File .\docs\tasks\dev-chat-smoke.ps1
```

The script POSTs credentials to `/api/auth/login`, reads the session token,
then sends a bearer-authenticated `POST /api/chat` with
`{"message":"Hi","history":[]}`. Verify exit code 0 and the line
`Dev chat returned HTTP 200 with a non-empty JSON reply.`. The script
prints check results only. Login or chat failure exits nonzero.

From the sibling backend checkout, run the same check with:

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ..\financial-assistant-frontend\docs\tasks\dev-chat-smoke.ps1
```

## Browser end-to-end check

1. From the frontend root, point this PowerShell session at the dev Worker:

   ```powershell
   $env:VITE_API_BASE_URL = 'https://financial-assistant-backend-dev.menuvis.workers.dev'
   npm.cmd run dev:local
   ```

2. Open the local URL printed by Vite. Sign in with the dedicated test
   account through a secure credential handoff, or use a browser session
   already signed in to that account.
3. Open Chat and send `Hi`. In the browser Network panel, verify that
   `POST /api/chat` targets the dev Worker, returns HTTP 200, and contains
   a non-empty string `reply`. Verify that the UUID v4 `Idempotency-Key`
   header is present and that the reply appears once in the UI.
4. Send `What did I just say?`. Verify the request history includes the
   preceding user and assistant turns, that the key differs from the
   previous request, and that the new reply appears.
5. Sign out of the browser session when finished. Record the target, checks
   run, and outcomes in the relevant checklist or version report. Record
   the deployed revision separately when CI or Cloudflare provides it.

If the API check passes and the browser request fails, check the request
URL and the browser Origin against the deployed Worker’s CORS settings.
Keep bearer tokens and financial payloads out of screenshots and logs.

When the browser receives HTTP 202, check that the pending status appears
and the next POST uses the same key and request body. After a network
failure or HTTP 503, use Retry and check that it sends the same key and body.
