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
/// SpectrumMedia(
///   aspectRatio: 16 / 9,
///   semanticLabel: 'The harbour at dawn',
///   caption: const Text('The harbour at dawn'),
///   child: Image.asset('images/harbour.jpg', fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class SpectrumMedia extends StatelessWidget {
  /// A frame round [child].
  const SpectrumMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = SpectrumIcons.image,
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
  final SpectrumIconData placeholderIcon;

  /// What the picture shows, for a screen reader.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.mediaStyle]: the frame's grey, the corner, the icon in an empty frame and
  /// the words under it.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).mediaStyle,
    ], const {});
    final c = part.colors;
    final picture = child;
    final radius =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.card);
    Widget frame = ColoredBox(
      color: part.look.backgroundColor ?? c.gray[100],
      child:
          picture ??
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SpectrumIcon(
                placeholderIcon,
                size: part.look.iconSize ?? part.px(24),
                color: part.iconInk(c.subdued),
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
              border: Border.all(color: c.gray[1000].withValues(alpha: 0.1)),
            ),
            child: ClipRRect(borderRadius: radius, child: frame),
          ),
        ),
        if (words != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 0),
            child: DefaultTextStyle(
              style: part.text(part.type.ui.s, part.ink(c.subdued)),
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
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
