# Figma icon source

Icons come from [Teamlocus Tank — Extension Icon pack](https://www.figma.com/design/IpO8Uu3xfjwsn1a3m6BdnD/Teamlocus-Tank?node-id=260-6862) (`node-id=260:6862`).

The glyph variant (`FileExtIconVariant.glyph`) uses [Extension Icon pack 2](https://www.figma.com/design/IpO8Uu3xfjwsn1a3m6BdnD/Teamlocus-Tank?node-id=299-7856) (`node-id=299:7856`), stored separately under `assets/glyph/`. The original pack in `assets/icons/` stays the default.

- **Manifest:** `tool/figma_icon_manifest.json` (124 frames, 122 unique extensions)
- **Figma file key:** `IpO8Uu3xfjwsn1a3m6BdnD`

## Import all SVGs

1. Create a [Figma personal access token](https://www.figma.com/developers/api#access-tokens) with file read access.
2. Run:

   ```powershell
   $env:FIGMA_TOKEN = "figd_..."
   .\tool\download_figma_icons.ps1
   dart run tool/generate_icon_registry.dart
   ```

3. Add a generic fallback `assets/icons/file.svg` if missing (used when an extension is unknown).
4. Commit updated `assets/icons/` and regenerated `lib/src/icon_ids.dart` / `extension_map.dart`.

## Duplicate frames in Figma

- **`.key`:** presentation icon → `key.svg`; certificate/private-key style → `key_ssl.svg` (only the SSL frame is exported as `key_ssl`; extension `key` maps to `key` / Keynote).
- **`.mp3`:** two identical frames; import keeps one.