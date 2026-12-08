# Chat idempotency

- [x] Generate a UUID v4 for each new send and keep it with the serialized body.
- [x] Use the original key and body for pending checks and retries.
- [x] Show a completed reply once and keep status and error messages out of API history.
- [x] Verify the sibling backend's chat route and CORS configuration against the supplied contract.
- [x] Check the API wrapper against mocked 200, 202, 400, 409, 503, and network failures.
- [x] Run the production build and check the diff for whitespace errors.
- [x] Verify pending checks, 503 and connection-failure retries, key and body reuse, one visible reply, and a fresh follow-up key in Edge with a mocked backend.
- [x] Sign in to the deployed dev Worker through Edge and confirm that Retry reuses the original key and body even when the browser cannot read a response.
- [ ] Recheck CORS, same-key replay, and conflict handling after the deployed dev Worker supports chat idempotency. The current deployment omits the header from preflight, returns differing replies for identical keyed requests, and does not return HTTP 409 for a different body using the same key. See [v003](../reports/v003.md).
