import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A thin line between two rows.
///
/// {@category Containers}
class HyperDivider extends StatelessWidget {
  /// A line, [indent] shorter at both ends.
  const HyperDivider({super.key, this.indent = 0});

  /// How much shorter it is at both ends.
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

/// The picture or the initials of a person. With [active] there is a green dot,
/// for somebody who is online.
///
/// {@category Display}
class HyperAvatar extends StatelessWidget {
  /// An avatar with [image], or with [initials] without one.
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

  /// The picture. The initials are shown until it has loaded.
  final ImageProvider? image;

  /// Its width. It grows with the text size.
  final double size;

  /// Whether the person is active now, which shows a green dot. Say it in a
  /// text beside it too.
  final bool active;

  /// The name for a screen reader, if it isn't written beside it.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.avatarStyle]: the background and the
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

/// A small coloured square with a white icon, for the start of a row that opens
/// a page of settings.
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

  /// The colour of the square; null takes the accent colour.
  final Color? color;

  /// Its width.
  final double size;

  /// The name for a screen reader, if there is no text beside it.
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
