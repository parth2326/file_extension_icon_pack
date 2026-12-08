import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'file_ext_icons_base.dart';
import 'icon_variant.dart';
import 'parse.dart';

/// Loads a package SVG by full asset key (works on macOS, iOS, Android, web, Windows, Linux).
class IconAssetSvg extends StatefulWidget {
  /// Loads [assetKey] (full `packages/...` path) from [DefaultAssetBundle].
  const IconAssetSvg({
    required this.assetKey,
    super.key,
    this.fallbackAssetKey,
    this.size = 32,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticsLabel,
    this.color,
  });

  /// Full Flutter asset key, e.g. from [iconAssetKey].
  final String assetKey;

  /// Optional secondary key if [assetKey] is missing.
  final String? fallbackAssetKey;

  /// Width and height of the rendered SVG.
  final double size;

  /// How the SVG fits within [size].
  final BoxFit fit;

  /// Alignment within the layout bounds.
  final AlignmentGeometry alignment;

  /// Optional accessibility label.
  final String? semanticsLabel;

  /// Optional tint color.
  final Color? color;

  @override
  State<IconAssetSvg> createState() => _IconAssetSvgState();
}

class _IconAssetSvgState extends State<IconAssetSvg> {
  String? _svg;
  Object? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(IconAssetSvg oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetKey != widget.assetKey ||
        oldWidget.fallbackAssetKey != widget.fallbackAssetKey) {
      _load();
    }
  }

  Future<void> _load() async {
    final bundle = DefaultAssetBundle.of(context);
    final keys = <String>[
      widget.assetKey,
      if (widget.fallbackAssetKey != null) widget.fallbackAssetKey!,
      iconAssetKeyForId(defaultIconId),
    ];

    for (final key in keys.toSet()) {
      try {
        final svg = await bundle.loadString(key);
        if (!mounted) return;
        setState(() {
          _svg = svg;
          _error = null;
        });
        return;
      } catch (e) {
        _error = e;
      }
    }
    if (mounted) setState(() => _svg = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_svg == null) {
      return SizedBox(width: widget.size, height: widget.size);
    }
    return SvgPicture.string(
      _svg!,
      width: widget.size,
      height: widget.size,
      fit: widget.fit,
      alignment: widget.alignment,
      semanticsLabel: widget.semanticsLabel,
      colorFilter: widget.color == null
          ? null
          : ColorFilter.mode(widget.color!, BlendMode.srcIn),
      placeholderBuilder: _error != null
          ? (_) => SizedBox(width: widget.size, height: widget.size)
          : null,
    );
  }
}

/// Builds full [iconAssetKey] for file-type lookup input.
String iconLookupAssetKey({
  required String name,
  String? path,
  String? extension,
  FileExtIconVariant variant = FileExtIconVariant.standard,
}) {
  return iconAssetKey(
    filenameForIconResolution(
      name: name,
      path: path,
      extension: extension,
    ),
    variant: variant,
  );
}