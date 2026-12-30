import 'dart:ui' show PointMode;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A thin line between two rows, or with [OneDivider.dotted] a dotted one, as
/// in a menu.
///
/// {@category Containers}
class OneDivider extends StatelessWidget {
  /// A line, [indent] shorter at both ends.
  const OneDivider({super.key, this.indent = 0}) : _dotted = false;

  /// A dotted line, [indent] from both ends.
  const OneDivider.dotted({super.key, this.indent = 0}) : _dotted = true;

  final bool _dotted;

  /// How much shorter it is at both ends.
  final double indent;

  @override
  Widget build(BuildContext context) {
    final c = OneTheme.of(context).colors;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: indent),
      child: _dotted
          ? CustomPaint(
              size: const Size(double.infinity, 1.4),
              painter: _DotsPainter(c.dots),
            )
          : SizedBox(
              height: 1,
              width: double.infinity,
              child: ColoredBox(color: c.rule),
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('indent', indent, defaultValue: 0.0))
      ..add(FlagProperty('dotted', value: _dotted, ifTrue: 'dotted'));
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawPoints(
      PointMode.points,
      [for (var x = 0.7; x < size.width; x += 4.2) Offset(x, y)],
      Paint()
        ..color = color
        ..strokeCap = StrokeCap.round
        ..strokeWidth = size.height,
    );
  }

  @override
  bool shouldRepaint(_DotsPainter old) => color != old.color;
}

/// [child] with avatars that are all [size] wide.
Widget oneAvatarsOf(double size, {required Widget child}) =>
    _AvatarSize(size: size, child: child);

class _AvatarSize extends InheritedWidget {
  const _AvatarSize({required this.size, required super.child});

  final double size;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AvatarSize>()?.size;

  @override
  bool updateShouldNotify(_AvatarSize old) => size != old.size;
}

/// The picture or the initials of a person. With [active] there is a green dot,
/// for somebody who is online.
///
/// {@category Display}
class OneAvatar extends StatelessWidget {
  /// An avatar with [image], or with [initials] without one.
  const OneAvatar({
    super.key,
    required this.initials,
    this.image,
    this.size = 30,
    this.active = false,
    this.semanticLabel,
    this.style,
  });

  /// One or two letters.
  final String initials;

  /// The picture. The initials are shown until it has loaded.
  final ImageProvider? image;

  /// Its width, if a [OneAvatarGroup] doesn't set one. It grows with the text
  /// size, up to half as wide again.
  final double size;

  /// The width of an avatar of [size] with the text size at [context].
  static double sizeAt(BuildContext context, double size) =>
      size *
      (MediaQuery.textScalerOf(context)
              .clamp(minScaleFactor: 1, maxScaleFactor: 1.5)
              .scale(16) /
          16);

  /// Whether the person is active now, which shows a green dot. Say it in a
  /// text beside it too.
  final bool active;

  /// The name for a screen reader, if it isn't written beside it.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.avatarStyle]: the background and the
  /// letters.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(
      context,
      [style, OneTheme.of(context).avatarStyle],
      {if (active) WidgetState.selected},
    );
    final c = part.colors;
    final picture = image;
    final size = sizeAt(context, _AvatarSize.of(context) ?? this.size);
    // The same person has the same colour wherever they stand.
    final hue =
        part.look.backgroundColor ??
        _colors[initials.codeUnits.fold(0, (a, b) => (a * 31 + b) % 97) %
            _colors.length];
    final own = part.isStrong
        ? Color.lerp(hue, const Color(0xFF000000), 0.42)!
        : hue;
    final ink = part.look.foregroundColor ?? oneOn(own);
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            part.surface(
              OneFace(fill: own, radius: size / 2),
              child: Center(
                child: Text(
                  initials,
                  // A count reads "+2" in every language, never "2+".
                  textDirection: initials.startsWith('+')
                      ? TextDirection.ltr
                      : null,
                  textScaler: TextScaler.noScaling,
                  style: _lettersOf(part, size, ink).copyWith(color: ink),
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
                  child: SizedBox.square(dimension: size * 0.3),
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
      ..add(DoubleProperty('size', size, defaultValue: 30.0))
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

TextStyle _lettersOf(OnePart part, double size, Color ink) => part.text(
  oneWeight(
    part.theme.textTheme.control,
    600,
  ).copyWith(letterSpacing: 0, fontSize: size * 0.38, height: 1.2),
  ink,
);

/// The text style of the letters in [avatar], when it is [size] wide.
TextStyle oneAvatarLetters(
  BuildContext context,
  OneAvatar avatar,
  double size,
) => _lettersOf(
  OnePart(context, [avatar.style, OneTheme.of(context).avatarStyle], const {}),
  size,
  const Color(0xFF000000),
);

/// A small coloured circle with a white icon, for the start of a row that opens
/// a page of settings.
///
/// ```dart
/// OneListTile(
///   leading: const OneTile(
///     icon: OneIcon(OneIcons.bell),
///     color: Color(0xFFFF6700),
///   ),
///   title: const Text('Notifications'),
///   onTap: openNotifications,
/// )
/// ```
///
/// {@category Display}
class OneTile extends StatelessWidget {
  /// [icon] on [color].
  const OneTile({
    super.key,
    required this.icon,
    this.color,
    this.size = 27,
    this.semanticLabel,
  });

  /// The icon.
  final Widget icon;

  /// The colour of the circle; null takes the accent colour.
  final Color? color;

  /// Its width.
  final double size;

  /// The name for a screen reader, if there is no text beside it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], const {});
    final fill = color ?? part.accent;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: part.surface(
        OneFace(fill: fill, radius: size / 2),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(
                color: oneOn(fill),
                size: size * 0.575,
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
