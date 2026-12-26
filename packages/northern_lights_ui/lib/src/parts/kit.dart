import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A hairline between two rows.
///
/// {@category Containers}
class AuroraDivider extends StatelessWidget {
  /// A line across its place, [indent] in from both ends.
  const AuroraDivider({super.key, this.indent = 0});

  /// How far it stands in from both ends.
  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: indent),
    child: SizedBox(
      height: 1,
      width: double.infinity,
      child: ColoredBox(color: AuroraTheme.of(context).colors.rule),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('indent', indent, defaultValue: 0.0));
  }
}

/// A person, as a round piece with their initials or their picture; lit from
/// below while [active].
///
/// {@category Display}
class AuroraAvatar extends StatelessWidget {
  /// [initials], or [image] over them.
  const AuroraAvatar({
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

  /// Its look over [AuroraThemeData.avatarStyle]: the light, the face and the
  /// letters.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).avatarStyle],
      {if (active) WidgetState.selected},
    );
    final c = part.colors;
    final picture = image;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: AuroraSurface(
        effects: part.effects,
        // The same person has the same colours wherever they stand.
        seed: initials.codeUnits.fold(0, (a, b) => (a * 31 + b) % 97) * 1.0,
        face: part.face(
          AuroraFace(
            fill: active && part.isPlain ? c.chosen : c.raised,
            hairline: active && part.isPlain ? 0.3 : 0.055,
            radius: size / 2,
            reach: 0,
            flare: active && !part.isPlain
                ? AuroraFlare(strength: 0.8, width: 0.95, height: size * 0.47)
                : null,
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
                Padding(
                  // Inside the edge, which stays lit.
                  padding: const EdgeInsets.all(2),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(image: picture, fit: BoxFit.cover),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
