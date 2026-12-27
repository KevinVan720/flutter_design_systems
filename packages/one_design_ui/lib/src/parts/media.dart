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
/// OneMedia(
///   aspectRatio: 16 / 9,
///   semanticLabel: 'The harbour at dawn',
///   caption: const Text('The harbour at dawn'),
///   child: Image.asset('images/harbour.jpg', fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class OneMedia extends StatelessWidget {
  /// A frame round [child].
  const OneMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = OneIcons.picture,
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
  final OneIconData placeholderIcon;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// Its look over [OneThemeData.mediaStyle]: the frame's grey, the corner, the icon in an empty frame and
  /// the words under it.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).mediaStyle,
    ], const {});
    final c = part.colors;
    final picture = child;
    final radius =
        part.look.borderRadius?.resolve(part.direction) ??
        // As round as a card on the page, less so on a card.
        BorderRadius.circular(
          (part.ground.isPage ? 26 : 12) * part.feel.corners!,
        );
    Widget frame = ColoredBox(
      color: part.look.backgroundColor ?? part.ground.fillColor(c),
      child:
          picture ??
          // In a small frame the icon is smaller too.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: OneIcon(
                placeholderIcon,
                size: part.look.iconSize ?? 36,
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
          child: ClipRRect(borderRadius: radius, child: frame),
        ),
        if (words != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
