# Restore this session

Session id: `8da224a9-c53a-420a-a42b-188d3186d1f2`

Resume it with `claude --resume 8da224a9-c53a-420a-a42b-188d3186d1f2` from this folder.

Topics to discuss, all in `lint_implementation.md`:

- the `name_what_it_is` setter bug (`isOfSetter` is never read);
- whether the `feature_auth` capability getters (`channel`, `providers`, `isRemembering`) should be an exception to `repository_methods_return_future`;
- splitting `AuthSessionStore` for `data_store_holds_state`;
- what `platform_io` needs before `feature_git`, `feature_mcp` and `feature_auth_firebase` can drop `dart:io`;
- a separate pass for `doc_comment_shape` (147 package docs).
