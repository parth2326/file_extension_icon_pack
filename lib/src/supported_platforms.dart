/// Flutter deployment targets supported by this package.
///
/// Uses only [flutter_svg], bundled assets, and [RootBundle] — no platform
/// channels or native code, so the same API works on every Flutter target below.
const List<String> supportedPlatforms = [
  'android',
  'ios',
  'web',
  'windows',
  'macos',
  'linux',
];

/// `true` when [platform] is a [supportedPlatforms] entry (case-insensitive).
bool isSupportedPlatform(String platform) {
  final p = platform.toLowerCase();
  return supportedPlatforms.contains(p);
}