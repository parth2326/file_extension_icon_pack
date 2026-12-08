import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'file_ext_icons_base.dart';
import 'icon_ids.dart';
import 'parse.dart';

/// Displays the file-type SVG for a filename or extension (e.g. `report.pdf` or `pdf`).
class FileExtIcon extends StatelessWidget {
  /// Creates an icon for [name], which may be a path, filename, or bare extension.
  const FileExtIcon(
    this.name, {
    super.key,
    this.path,
    this.extension,
    this.size = 32,
    this.semanticsLabel,
    this.color,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });

  /// Filename, path, or extension used to pick the icon.
  final String name;

  /// Optional full path when [name] omits the extension (e.g. from a file picker).
  final String? path;

  /// Optional dot-less extension when only type is known (case-insensitive).
  final String? extension;

  /// Width and height of the icon.
  final double size;

  /// Optional accessibility label.
  final String? semanticsLabel;

  /// Tint color applied to the SVG (when supported by the asset).
  final Color? color;

  /// How the SVG fits within [size].
  final BoxFit fit;

  /// Alignment within the layout bounds.
  final AlignmentGeometry alignment;

  String get _lookupInput => filenameForIconResolution(
        name: name,
        path: path,
        extension: extension,
      );

  @override
  Widget build(BuildContext context) {
    final assetPath = iconPackageAssetPath(_lookupInput);
    final fallbackPath = iconPackageAssetPathForId(defaultIconId);
    Widget svgPicture(String path) {
      return SvgPicture.asset(
        path,
        package: kPackageName,
        width: size,
        height: size,
        fit: fit,
        alignment: alignment,
        semanticsLabel: semanticsLabel,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color!, BlendMode.srcIn),
        errorBuilder: (context, error, stackTrace) {
          if (path == fallbackPath) {
            return SizedBox(width: size, height: size);
          }
          return svgPicture(fallbackPath);
        },
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Center(child: svgPicture(assetPath)),
    );
  }
}