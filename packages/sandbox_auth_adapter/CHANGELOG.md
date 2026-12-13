## Unreleased

- `SandboxAuthAdapter.create(...)` → `createSandboxAuthAdapter(...)`.
- **Renamed:** `SandboxAuthBackend` → `SandboxAuthDatasource`. It now takes a `SandboxAuthStore`, which holds the codes it sent.

## 0.1.0

- `SandboxAuthAdapter` and `SandboxAuthBackend`: every `feature_auth` contract, offline, with saved or temporary accounts and failures on demand.
- `SandboxInboxOverlayView`: the emails and codes that would have been sent.
