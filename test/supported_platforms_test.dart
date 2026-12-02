import 'package:file_extension_icon_pack/file_extension_icon_pack.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('documents all primary Flutter targets', () {
    expect(
      supportedPlatforms,
      containsAll(<String>['android', 'ios', 'web', 'windows', 'macos', 'linux']),
    );
    expect(supportedPlatforms.length, 6);
  });

  test('isSupportedPlatform is case-insensitive', () {
    expect(isSupportedPlatform('Web'), isTrue);
    expect(isSupportedPlatform('unknown'), isFalse);
  });

  test('package identifiers match pub and bundle id', () {
    expect(kDartPackageName, 'file_extension_icon_pack');
    expect(kBundleIdentifier, 'com.arpan.fileextentionicon');
    expect(kPackageName, kDartPackageName);
  });

  test('current test host platform is listed when recognized', () {
    final name = defaultTargetPlatform.name;
    if (name == 'fuchsia') return;
    if (name == 'ohos') return;
    expect(
      isSupportedPlatform(name),
      isTrue,
      reason: 'Unexpected defaultTargetPlatform: $name',
    );
  });
}