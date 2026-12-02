# Contributing

Thank you for helping improve **file_extension_icon_pack** (bundle id `com.arpan.fileextentionicon`).

## Governance (maintainer review)

This project is **open source** (MIT) and **free for everyone to use**, but **changes to the canonical repository are not accepted directly**.

1. **No direct pushes** to `main` for outside contributors (branch protection enforces this once configured on GitHub).
2. **Open a Pull Request** with a clear description and tests if applicable.
3. A **maintainer reviews manually** and will **merge** or **reject** the PR.
4. Only merged changes appear in the next **pub.dev** release.

## What we accept

- New file extensions mapped to existing icons
- New icon assets (must be **your own work** or **clearly licensed**, e.g. MIT/CC0)
- Bug fixes and documentation improvements
- Performance or API improvements that stay backward compatible (or include a migration note)

## What we do not accept

- Copying commercial icon sets without license
- Breaking API changes without discussion in an issue first
- Unrelated tooling or drive-by refactors

## How to submit a change request

1. Fork the repository on GitHub.
2. Create a branch: `feature/my-change` or `fix/issue-description`.
3. Run locally:
   ```bash
   fvm flutter pub get
   fvm flutter analyze
   fvm flutter test
   ```
4. Open a Pull Request against `main` and fill out the template (if present).
5. Wait for maintainer review.

## Adding an extension mapping

Edit `lib/src/extension_map.dart` and add the lowercase extension (no dot). Prefer reusing an existing icon when the file type is in the same family.

## Adding a new icon

1. Add `assets/icons/<id>.svg` (32×32 viewBox recommended).
2. Add `<id>` to `kIconIds` in `lib/src/icon_ids.dart`.
3. Reference `<id>` in `extensionToIcon` when mapping extensions.
4. Mention license/source in the PR description.

Questions? Open a [GitHub Issue](https://github.com/parth2326/file_extension_icon_pack/issues).