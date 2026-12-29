import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A picture or a film in a rounded frame, with words under it, and what
/// stands in its place while there is none.
///
/// ```dart
/// NothingMedia(
///   aspectRatio: 16 / 9,
///   semanticLabel: 'The harbour at dawn',
///   caption: const Text('The harbour at dawn'),
///   child: Image.asset('images/harbour.jpg', fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class NothingMedia extends StatelessWidget {
  /// A frame round [child].
  const NothingMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = NothingIcons.picture,
    this.semanticLabel,
    this.style,
  });

  /// The picture; null while there is none.
  final Widget? child;

  /// Its width over its height; the picture's own when null.
  final double? aspectRatio;

  /// Words under it.
  final Widget? caption;

  /// What stands in the frame while there is no picture.
  final NothingIconData placeholderIcon;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.mediaStyle]: the frame's grey, the corner, the icon in an empty frame and
  /// the words under it.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).mediaStyle,
    ], const {});
    final c = part.colors;
    final picture = child;
    final radius =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(math.min(16, part.corners.card));
    Widget frame = ColoredBox(
      color: part.look.backgroundColor ?? c.disc,
      child:
          picture ??
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: NothingIcon(
                placeholderIcon,
                size: part.look.iconSize ?? 26,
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
            child: ClipRRect(borderRadius: radius, child: frame),
          ),
        ),
        if (words != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
