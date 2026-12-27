import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A hairline between two rows.
///
/// {@category Containers}
class NothingDivider extends StatelessWidget {
  /// A line across its place, [indent] in from both ends.
  const NothingDivider({super.key, this.indent = 0});

  /// How far it stands in from both ends.
  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: indent),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: NothingTheme.of(context).colors.line),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('indent', indent, defaultValue: 0.0));
  }
}

TextStyle _letters(NothingPart part, double size) => part.text(
  part.type.caption.copyWith(
    fontSize: size / 3,
    height: 1.2,
    fontVariations: const [FontVariation.weight(500)],
  ),
  part.ink(part.colors.ink),
);

/// How wide the letters of [avatar] are. Not exported.
double nothingInitialsWidth(BuildContext context, NothingAvatar avatar) {
  final part = NothingPart(context, [
    avatar.style,
    NothingTheme.of(context).avatarStyle,
  ], const {});
  final letters = TextPainter(
    text: TextSpan(
      text: avatar.initials,
      style: DefaultTextStyle.of(context).style
          .merge(_letters(part, avatar.size)),
    ),
    textDirection: part.direction,
  )..layout();
  final width = letters.width;
  letters.dispose();
  return width;
}

/// A person, as a disc with their initials or their picture; a green dot at
/// its foot while they are [active].
///
/// {@category Display}
class NothingAvatar extends StatelessWidget {
  /// [initials], or [image] over them.
  const NothingAvatar({
    super.key,
    required this.initials,
    this.image,
    this.size = 36,
    this.active = false,
    this.semanticLabel,
    this.style,
  });

  /// One or two letters.
  final String initials;

  /// Their picture, over the letters once it is there.
  final ImageProvider? image;

  /// How wide it is.
  final double size;

  /// Whether they are at something now. Say what in words beside it.
  final bool active;

  /// Their name for a screen reader, where it does not stand beside it.
  final String? semanticLabel;

  /// Its look over [NothingThemeData.avatarStyle]: the disc and the
  /// letters.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(
      context,
      [style, NothingTheme.of(context).avatarStyle],
      {if (active) WidgetState.selected},
    );
    final c = part.colors;
    final picture = image;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: NothingSurface(
        face: part.face(NothingFace(fill: c.disc, radius: double.infinity)),
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Text(
                  initials,
                  // A count reads "+2" in every language, never "2+".
                  textDirection: initials.startsWith('+')
                      ? TextDirection.ltr
                      : null,
                  textScaler: TextScaler.noScaling,
                  style: _letters(part, size),
                ),
              ),
              if (picture != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(image: picture, fit: BoxFit.cover),
                  ),
                ),
              if (active)
                PositionedDirectional(
                  end: -1,
                  bottom: -1,
                  child: Container(
                    width: size * 0.25 + 4,
                    height: size * 0.25 + 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.success,
                      border: Border.all(color: c.card, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 36.0))
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
