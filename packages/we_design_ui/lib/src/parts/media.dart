import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawClipRRect;

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A picture or a video with round corners and a caption. While there is none,
/// it shows an icon.
///
/// ```dart
/// WeMedia(
///   aspectRatio: 16 / 9,
///   semanticLabel: 'The harbour at dawn',
///   caption: const Text('The harbour at dawn'),
///   child: Image.asset('images/harbour.jpg', fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class WeMedia extends StatelessWidget {
  /// A frame for [child].
  const WeMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = WeIcons.album,
    this.semanticLabel,
    this.style,
  });

  /// The picture; null while there is none.
  final Widget? child;

  /// The width divided by the height; when null, that of the picture.
  final double? aspectRatio;

  /// A text under the picture.
  final Widget? caption;

  /// The icon while there is no picture.
  final WeIconData placeholderIcon;

  /// A description of the picture for a screen reader.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.mediaStyle]. `foregroundColor` and
  /// `textStyle` are for the [caption].
  ///
  /// Uses only these, `backgroundColor`, `borderRadius`, `iconColor` and
  /// `iconSize`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).mediaStyle,
    ], const {});
    final c = part.colors;
    final picture = child;
    final radius =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.tag);
    Widget frame = ColoredBox(
      color: part.look.backgroundColor ?? c.fill,
      child:
          picture ??
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: WeIcon(
                placeholderIcon,
                size: part.look.iconSize ?? 24,
                color: part.iconInk(c.inkMuted),
                applyTextScaling: false,
              ),
            ),
          ),
    );
    if (aspectRatio case final ratio?) {
      frame = AspectRatio(aspectRatio: ratio, child: frame);
    }
    final words = caption;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: semanticLabel,
          excludeSemantics: semanticLabel != null,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            // A hairline over the picture's own edge.
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: c.isDark
                    ? const Color(0x1CFFFFFF)
                    : const Color(0x14000000),
              ),
            ),
            child: RawClipRRect(borderRadius: radius, child: frame),
          ),
        ),
        if (words != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: DefaultTextStyle(
              style: part.text(part.type.secondary, part.ink(c.inkMuted)),
              child: words,
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
