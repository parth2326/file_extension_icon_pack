import 'package:flutter/widgets.dart';

import 'file_ext_icons_base.dart';
import 'icon_asset_widget.dart';
import 'icon_variant.dart';
import 'parse.dart';

/// Displays the file-type SVG for a filename or extension (e.g. `report.pdf` or `pdf`).
class FileExtIcon extends StatelessWidget {
  /// Creates an icon for [name], which may be a path, filename, or bare extension.
  const FileExtIcon(
    this.name, {
    super.key,
    this.path,
    this.extension,
    this.variant = FileExtIconVariant.standard,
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

  /// Artwork set. [FileExtIconVariant.standard] is the original pack.
  /// [FileExtIconVariant.glyph] loads the glyph icons.
  final FileExtIconVariant variant;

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

  @override
  Widget build(BuildContext context) {
    final lookup = filenameForIconResolution(
      name: name,
      path: path,
      extension: extension,
    );
    final iconId = resolveIconId(lookup);
    return IconAssetSvg(
      assetKey: iconAssetKeyForId(iconId, variant: variant),
      fallbackAssetKey: variant == FileExtIconVariant.glyph
          ? iconAssetKeyForId(iconId)
          : iconAssetKeyForId(defaultIconId),
      size: size,
      fit: fit,
      alignment: alignment,
      semanticsLabel: semanticsLabel,
      color: color,
    );
  }
}