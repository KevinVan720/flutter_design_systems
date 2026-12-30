import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawClipRRect;

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A picture or a video in a rounded frame, with a caption below it.
///
/// ```dart
/// AuroraMedia(
///   aspectRatio: 16 / 9,
///   semanticLabel: 'The harbour at dawn',
///   caption: const Text('The harbour at dawn'),
///   child: Image.asset('images/harbour.jpg', fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class AuroraMedia extends StatelessWidget {
  /// A frame around [child].
  const AuroraMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = AuroraIcons.picture,
    this.semanticLabel,
    this.style,
  });

  /// The picture; null shows the [placeholderIcon].
  final Widget? child;

  /// Its width divided by its height; null takes that of the picture.
  final double? aspectRatio;

  /// The caption.
  final Widget? caption;

  /// The icon that is shown while there is no picture.
  final AuroraIconData placeholderIcon;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.mediaStyle]: the background, the corners, the icon without a picture and the
  /// caption.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).mediaStyle,
    ], const {});
    final c = part.colors;
    final picture = child;
    final radius =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(16);
    Widget frame = ColoredBox(
      color: part.look.backgroundColor ?? c.raised,
      child:
          picture ??
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: AuroraIcon(
                placeholderIcon,
                size: part.look.iconSize ?? 26,
                color: part.iconInk(c.inkFaint),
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
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
            child: DefaultTextStyle(
              style: part.text(
                part.theme.textTheme.secondary,
                part.ink(c.inkMuted),
              ),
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
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
