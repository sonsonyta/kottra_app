import 'dart:convert';

import 'package:flutter/material.dart';

/// Rounded store logo. [logo] is either an http(s) URL or a base64 `data:` URL
/// (the POS saves uploads as the latter). Shows a store icon when the logo is
/// missing, still loading or can't be displayed.
class StoreLogo extends StatefulWidget {
  const StoreLogo({
    super.key,
    required this.logo,
    required this.color,
    this.size = 44,
  });

  final String? logo;

  /// Tint for the fallback icon and its background.
  final Color color;
  final double size;

  @override
  State<StoreLogo> createState() => _StoreLogoState();
}

class _StoreLogoState extends State<StoreLogo> {
  // Kept in state so rebuilds don't decode the base64 payload again.
  ImageProvider? _image;

  @override
  void initState() {
    super.initState();
    _image = _resolve(widget.logo);
  }

  @override
  void didUpdateWidget(StoreLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.logo != widget.logo) _image = _resolve(widget.logo);
  }

  static ImageProvider? _resolve(String? logo) {
    if (logo == null) return null;
    if (logo.startsWith('data:')) {
      final comma = logo.indexOf(',');
      if (comma < 0) return null;
      try {
        return MemoryImage(
          base64Decode(base64.normalize(logo.substring(comma + 1).trim())),
        );
      } on FormatException {
        return null;
      }
    }
    if (logo.startsWith('https://') || logo.startsWith('http://')) {
      return NetworkImage(logo);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    final fallback = ColoredBox(
      color: widget.color.withValues(alpha: 0.12),
      child: Center(child: Icon(Icons.store_rounded, color: widget.color)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox.square(
        dimension: widget.size,
        child: image == null
            ? fallback
            : Image(
                image: image,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                frameBuilder: (_, child, frame, _) => frame == null
                    ? fallback
                    // White backing keeps transparent logos legible in dark mode.
                    : ColoredBox(color: Colors.white, child: child),
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
