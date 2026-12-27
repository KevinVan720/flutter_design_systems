import 'dart:ui' show PointMode;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A line between two rows; [OneDivider.dotted] is the finer one of a menu, of
/// the list at the side and after a name.
///
/// {@category Containers}
class OneDivider extends StatelessWidget {
  /// A line across its place, [indent] in from both ends.
  const OneDivider({super.key, this.indent = 0}) : _dotted = false;

  /// A row of dots across its place, [indent] in from both ends.
  const OneDivider.dotted({super.key, this.indent = 0}) : _dotted = true;

  final bool _dotted;

  /// How far it stands in from both ends.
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

/// [child] whose avatars are all [size] wide. Not exported.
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

/// A person, as a disc in their own colour with their initials, or their
/// picture.
///
/// While they are [active] a green dot stands at its edge.
///
/// {@category Display}
class OneAvatar extends StatelessWidget {
  /// [initials], or [image] over them.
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

  /// Their picture, over the letters once it is there.
  final ImageProvider? image;

  /// How wide it is; in an [OneAvatarGroup] the group says so. With larger
  /// words around it it grows too, up to half as wide again.
  final double size;

  /// How wide an avatar of [size] is among the words at [context].
  static double sizeAt(BuildContext context, double size) =>
      size *
      (MediaQuery.textScalerOf(context)
              .clamp(minScaleFactor: 1, maxScaleFactor: 1.5)
              .scale(16) /
          16);

  /// Whether they are at something now. Say what in words beside it.
  final bool active;

  /// Their name for a screen reader, where it does not stand beside it.
  final String? semanticLabel;

  /// Its look over [OneThemeData.avatarStyle]: the levers, the face and the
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

/// The letters of [avatar] as it draws them [size] wide. Not exported.
TextStyle oneAvatarLetters(
  BuildContext context,
  OneAvatar avatar,
  double size,
) => _lettersOf(
  OnePart(context, [avatar.style, OneTheme.of(context).avatarStyle], const {}),
  size,
  const Color(0xFF000000),
);

/// A small disc in a colour with a white icon on it, before the words of a row
/// that opens a page of settings.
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

  /// The disc's colour; the accent when null.
  final Color? color;

  /// How wide it is.
  final double size;

  /// What a screen reader calls it, where no words stand beside it.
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
