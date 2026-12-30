import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A picture or a video with round corners and a caption. While there is none,
/// it shows an icon.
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
  /// A frame for [child].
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

  /// The width divided by the height; when null, that of the picture.
  final double? aspectRatio;

  /// A text under the picture.
  final Widget? caption;

  /// The icon while there is no picture.
  final SpectrumIconData placeholderIcon;

  /// A description of the picture for a screen reader.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.mediaStyle]. `foregroundColor` and
  /// `textStyle` are for the [caption].
  ///
  /// Uses only these, `backgroundColor`, `borderRadius`, `iconColor` and
  /// `iconSize`.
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
