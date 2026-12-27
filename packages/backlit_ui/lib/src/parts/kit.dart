import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A thin line between two rows.
///
/// {@category Containers}
class BacklitDivider extends StatelessWidget {
  /// A line across its place, [indent] in from both ends.
  const BacklitDivider({super.key, this.indent = 0});

  /// How far it stands in from both ends.
  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: indent),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: BacklitTheme.of(context).colors.rule),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('indent', indent, defaultValue: 0.0));
  }
}

/// A person, as a round panel with their initials or their picture; with a lamp
/// behind it while [active].
///
/// {@category Display}
class BacklitAvatar extends StatelessWidget {
  /// [initials], or [image] over them.
  const BacklitAvatar({
    super.key,
    required this.initials,
    this.image,
    this.size = 38,
    this.active = false,
    this.semanticLabel,
    this.style,
  });

  /// One or two letters.
  final String initials;

  /// Their picture, over the letters once it is there.
  final ImageProvider? image;

  /// How wide it is at the usual text size. It grows with larger text, up to
  /// half as wide again.
  final double size;

  /// Whether they are at something now. Say what in words beside it.
  final bool active;

  /// Their name for a screen reader, where it does not stand beside it.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.avatarStyle]: the light, the panel and the
  /// letters.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(
      context,
      [style, BacklitTheme.of(context).avatarStyle],
      {if (active) WidgetState.selected},
    );
    final c = part.colors;
    final picture = image;
    final size = this.size * backlitAvatarScale(context);
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      // It stays round where there is less room for it.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: BacklitSurface(
          effects: part.effects,
          face: part.face(
            BacklitFace(
              fill: BacklitOnRaised.of(context) ? c.panel : c.raised,
              radius: size / 2,
              touch: 0,
              lamp: active && !part.isPlain
                  ? BacklitLamp(power: 0.24, gap: size * 0.14)
                  : null,
              edge: active && part.isPlain ? c.ink : null,
            ),
          ),
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: Text(
                    initials,
                    // A count reads "+2" in either direction.
                    textDirection: initials.startsWith('+')
                        ? TextDirection.ltr
                        : null,
                    textScaler: TextScaler.noScaling,
                    style: part.text(
                      part.theme.textTheme.caption.copyWith(
                        fontSize: size / 3,
                        height: 1.2,
                        fontVariations: const [FontVariation.weight(600)],
                      ),
                      part.ink(c.ink),
                    ),
                  ),
                ),
                if (picture != null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(image: picture, fit: BoxFit.cover),
                    ),
                  ),
              ],
            ),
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
      ..add(DoubleProperty('size', size, defaultValue: 38.0))
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
