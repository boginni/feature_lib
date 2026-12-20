## Unreleased

- **Renamed:** the package is now `feature_auth_custom` (was `custom_auth_adapter`), so every auth implementation sits next to `feature_auth`. Change the dependency's name and path, and the import: `package:feature_auth_custom/feature_auth_custom.dart`.
- `CustomAuthAdapter.create(...)` → `createCustomAuthAdapter(...)`.
- **Renamed:** the `Custom...Backend` contracts → `Custom...Datasource`.
- **Added:** `createCustomAuthAdapter(accountDeletion: ...)`, over a `CustomAccountDeletionDatasource`.
- **Added:** `createCustomAuthAdapter(profile: ..., passwordChange: ...)`, over a `CustomProfileDatasource` and a `CustomPasswordChangeDatasource`. Each answers with the tokens the session keeps.

## 0.1.0

- `CustomAuthAdapter`: every `feature_auth` contract over backends the app implements.
