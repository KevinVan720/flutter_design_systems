import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A hairline between two rows.
///
/// {@category Containers}
class HyperDivider extends StatelessWidget {
  /// A line across its place, [indent] in from both ends.
  const HyperDivider({super.key, this.indent = 0});

  /// How far it stands in from both ends.
  final double indent;

  @override
  Widget build(BuildContext context) {
    final colors = HyperTheme.of(context).colors;
    final strong = MediaQuery.maybeHighContrastOf(context) ?? false;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: indent),
      child: SizedBox(
        height: strong ? 1 : 0.5,
        width: double.infinity,
        child: ColoredBox(
          color: strong
              ? colors.rule
              : HyperGround.of(context).ruleColor(colors),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('indent', indent, defaultValue: 0.0));
  }
}

/// A person, as a disc in their own colour with their initials, or their
/// picture.
///
/// While they are [active] a green dot stands at its edge.
///
/// {@category Display}
class HyperAvatar extends StatelessWidget {
  /// [initials], or [image] over them.
  const HyperAvatar({
    super.key,
    required this.initials,
    this.image,
    this.size = 40,
    this.active = false,
    this.semanticLabel,
    this.style,
  });

  /// One or two letters.
  final String initials;

  /// Their picture, over the letters once it is there.
  final ImageProvider? image;

  /// How wide it is; it grows with the reader's text size.
  final double size;

  /// Whether they are at something now. Say what in words beside it.
  final bool active;

  /// Their name for a screen reader, where it does not stand beside it.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.avatarStyle]: the levers, the face and the
  /// letters.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(
      context,
      [style, HyperTheme.of(context).avatarStyle],
      {if (active) WidgetState.selected},
    );
    final c = part.colors;
    final picture = image;
    // The same person has the same colour wherever they stand.
    final own =
        part.look.backgroundColor ??
        Color.lerp(
          _colors[initials.codeUnits.fold(0, (a, b) => (a * 31 + b) % 97) %
              _colors.length],
          const Color(0xFF000000),
          part.isStrong ? 0.4 : 0,
        )!;
    final ink = part.look.foregroundColor ?? hyperOn(own);
    final side = hyperGrown(context, size);
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: Stack(
          fit: StackFit.expand,
          children: [
            part.surface(
              HyperFace(fill: own, radius: side / 2),
              child: Center(
                child: Text(
                  initials,
                  // A count reads "+2" in every language, never "2+".
                  textDirection: initials.startsWith('+')
                      ? TextDirection.ltr
                      : null,
                  textScaler: TextScaler.noScaling,
                  style: part
                      .text(
                        part.theme.textTheme.control.copyWith(
                          fontSize: side * 0.35,
                          height: 1.2,
                        ),
                        ink,
                      )
                      .copyWith(color: ink),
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
            if (active)
              Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.success,
                    border: Border.all(color: c.card, width: 2),
                  ),
                  child: SizedBox.square(dimension: side * 0.3),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static const _colors = [
    Color(0xFFD9502B),
    Color(0xFF6D5BD0),
    Color(0xFF1F7A4D),
    Color(0xFF0B6BCB),
    Color(0xFFB0436E),
    Color(0xFF8A6A1F),
  ];

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(DoubleProperty('size', size, defaultValue: 40.0))
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A small square in a colour with a white icon on it, before the words of a
/// row that opens a page of settings.
///
/// ```dart
/// HyperListTile(
///   leading: const HyperTile(
///     icon: HyperIcon(HyperIcons.bell),
///     color: Color(0xFFFF6700),
///   ),
///   title: const Text('Notifications'),
///   showChevron: true,
///   onTap: openNotifications,
/// )
/// ```
///
/// {@category Display}
class HyperTile extends StatelessWidget {
  /// [icon] on [color].
  const HyperTile({
    super.key,
    required this.icon,
    this.color,
    this.size = 28,
    this.semanticLabel,
  });

  /// The icon.
  final Widget icon;

  /// The square's colour; the accent when null.
  final Color? color;

  /// How wide it is.
  final double size;

  /// What a screen reader calls it, where no words stand beside it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, const [], const {});
    final fill = color ?? part.accent;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: part.surface(
        HyperFace(fill: fill, radius: size * 0.264, smooth: HyperFace.soft),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(
                // White on every colour, as a row of tiles is read by.
                color: const Color(0xFFFFFFFF),
                size: size * 0.68,
                applyTextScaling: false,
              ),
              child: icon,
            ),
          ),
        ),
      ),
    );
  }
}
