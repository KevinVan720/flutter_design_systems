import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A thin line between two things.
///
/// {@category Containers}
class WeDivider extends StatelessWidget {
  /// A line across its place, [indent] in from both ends.
  const WeDivider({super.key, this.indent = 0});

  /// How far it stands in from both ends.
  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: indent),
    child: const WeHairline(),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('indent', indent, defaultValue: 0.0));
  }
}

TextStyle _letters(WePart part, double size) => part.text(
  part.type.caption.copyWith(
    fontSize: size * 0.38,
    height: 1.2,
    fontWeight: FontWeight.w500,
  ),
  part.ink(const Color(0xFFFFFFFF)),
);

// Which of WeUI's colours stands under [initials]: always the same.
Color _colour(WeColors c, String initials) {
  final all = [c.warning, c.indigo, c.purple, c.blue];
  return all[initials.codeUnits.fold(0, (a, b) => a + b) % all.length];
}

/// How wide the letters of [avatar] are. Not exported.
double weInitialsWidth(BuildContext context, WeAvatar avatar) {
  final part = WePart(context, [
    avatar.style,
    WeTheme.of(context).avatarStyle,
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

/// A person, as a square with small round corners: their initials in white on a
/// colour of their own, or their picture. A green dot is at its foot while they
/// are [active].
///
/// {@category Display}
class WeAvatar extends StatelessWidget {
  /// [initials], or [image] over them.
  const WeAvatar({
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

  /// Its look over [WeThemeData.avatarStyle]: the ground, the
  /// corner and the letters.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(
      context,
      [style, WeTheme.of(context).avatarStyle],
      {if (active) WidgetState.selected},
    );
    final c = part.colors;
    final picture = image;
    // The one that counts the rest is grey.
    final counts = initials.startsWith('+');
    final face = part.face(
      WeFace(
        fill: counts ? c.fill : _colour(c, initials),
        radius: part.corners.tag,
      ),
    );
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: WeSurface(
        face: face,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: Text(
                  initials,
                  // A count reads "+2" in every language, never "2+".
                  textDirection: counts ? TextDirection.ltr : null,
                  textScaler: TextScaler.noScaling,
                  style: _letters(
                    part,
                    size,
                  ).copyWith(color: counts ? part.ink(c.inkMuted) : null),
                ),
              ),
              if (picture != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius:
                        face.corners ?? BorderRadius.circular(face.radius),
                    image: DecorationImage(image: picture, fit: BoxFit.cover),
                  ),
                ),
              if (active)
                PositionedDirectional(
                  end: -3,
                  bottom: -3,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.accent,
                      border: Border.all(color: c.card, width: 1.5),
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
