/// Extracts a normalized extension from a filename or bare extension string.
///
/// Supports:
/// - Full paths: `C:\docs\report.pdf` → `pdf`
/// - Filenames: `report.pdf` → `pdf`
/// - Extension without dot: `pdf` → `pdf`
/// - Extension with dot: `.pdf` or `.PDF` → `pdf`
/// - Compound names use the last segment: `archive.tar.gz` → `gz`
String normalizeExtension(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return '';

  if (!trimmed.contains('/') && !trimmed.contains(r'\')) {
    final withoutDot = trimmed.startsWith('.') ? trimmed.substring(1) : trimmed;
    if (!withoutDot.contains('.')) {
      return withoutDot.toLowerCase();
    }
  }

  final segments = trimmed.split(RegExp(r'[/\\]'));
  final base = segments.isNotEmpty ? segments.last : trimmed;
  final dot = base.lastIndexOf('.');
  if (dot <= 0) return '';
  return base.substring(dot + 1).toLowerCase();
}

/// Chooses the best filename/path for [resolveIconId] / [FileExtIcon].
///
/// Extension comparison is always case-insensitive via [normalizeExtension].
String filenameForIconResolution({
  String name = '',
  String? path,
  String? extension,
}) {
  String? withDottedBasename(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    final base = trimmed.split(RegExp(r'[/\\]')).last;
    final dot = base.lastIndexOf('.');
    if (dot > 0 && dot < base.length - 1) {
      return trimmed;
    }
    return null;
  }

  final fromName = withDottedBasename(name);
  if (fromName != null) return fromName;

  final fromPath = withDottedBasename(path);
  if (fromPath != null) return fromPath;

  final ext = extension?.trim();
  if (ext != null && ext.isNotEmpty) {
    return 'file.$ext';
  }

  final trimmedName = name.trim();
  if (trimmedName.isNotEmpty && normalizeExtension(trimmedName).isNotEmpty) {
    return trimmedName;
  }
  return trimmedName;
}