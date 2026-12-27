import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/metrics.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Someone's face, or an agent's mark: a picture, one or two letters, or an
/// icon.
///
/// ```dart
/// AntAvatar(
///   semanticLabel: 'Ada Lovelace',
///   child: Image.network(ada.picture, fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class AntAvatar extends StatelessWidget {
  /// A disc with a picture ([child]), [initials] or an [icon].
  const AntAvatar({
    super.key,
    this.child,
    this.initials,
    this.icon,
    this.hue,
    this.square = false,
    this.size = AntSize.middle,
    this.dimension,
    this.semanticLabel,
    this.style,
  });

  /// The picture; it fills the disc.
  final Widget? child;

  /// One or two letters, where there is no picture.
  final String? initials;

  /// The sign where there is neither; a person's outline when null.
  final Widget? icon;

  /// The colour under the letters or the sign; grey when null.
  final AntHue? hue;

  /// Whether it is a rounded square: for a team, an agent, a thing.
  final bool square;

  /// How wide it is: 24, 32 or 40, and on a phone 32, 44 or 56.
  final AntSize size;

  /// How wide it is, where [size] does not fit.
  final double? dimension;

  /// Whose it is, for a screen reader. Where the name stands beside it, leave
  /// it out.
  final String? semanticLabel;

  /// Its look over [AntThemeData.avatarStyle]: the ground, the letters and the
  /// corner.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final group = _Grouped.of(context);
    final part = AntPart(
      context,
      [style, AntTheme.of(context).avatarStyle],
      const {},
      size: group?.size ?? size,
    );
    final c = part.colors;
    final own = hue;
    final side = dimension ?? group?.dimension ?? _side(part);
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(
          group?.square ?? square
              ? (part.isMobile ? part.corners.base : part.radius)
              : side / 2,
        );
    final ink = part.ink(c.onSolid);
    final letters = initials;
    final Widget sign;
    if (letters != null) {
      sign = MediaQuery.withNoTextScaling(
        child: ConstrainedBox(
          // In a group the next one covers a quarter.
          constraints: BoxConstraints(
            maxWidth: math.max(0, side - (group == null ? 8 : 18)),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              letters,
              maxLines: 1,
              softWrap: false,
              // A count's sign stays before it.
              textDirection: letters.startsWith('+') ? TextDirection.ltr : null,
              style: part
                  .text(part.type.base, ink)
                  .copyWith(
                    fontSize: dimension == null
                        ? part.type.base.fontSize
                        : side * 14 / 32,
                    height: 1,
                  ),
            ),
          ),
        ),
      );
    } else {
      sign = IconTheme.merge(
        data: IconThemeData(
          color: part.iconInk(c.onSolid),
          size: dimension != null
              ? side / 2
              : switch (part.size) {
                  AntSize.small => part.type.base.fontSize,
                  AntSize.middle => side * 18 / 32,
                  AntSize.large => side * 24 / 40,
                },
          applyTextScaling: false,
        ),
        child: icon ?? const AntIcon(AntIcons.userOutlined),
      );
    }
    return Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: ClipRRect(
          borderRadius: corners,
          child: ColoredBox(
            color:
                part.look.backgroundColor ??
                (own != null
                    ? c.hue(own)[6]
                    : child != null
                    ? c.fillTertiary
                    : c.isStrong
                    ? c.textSecondary
                    : c.textQuaternary),
            child: child ?? Center(child: sign),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(EnumProperty<AntHue>('hue', hue, defaultValue: null))
      ..add(FlagProperty('square', value: square, ifTrue: 'square'))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// Several [AntAvatar]s over one another: who works on something.
///
/// ```dart
/// AntAvatarGroup(
///   semanticLabel: 'Ada, Mia and Leo',
///   children: [for (final p in people) AntAvatar(initials: p.initials)],
/// )
/// ```
///
/// {@category Containers}
class AntAvatarGroup extends StatelessWidget {
  /// The discs [children].
  const AntAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = AntSize.middle,
    this.dimension,
    this.square = false,
    this.semanticLabel,
    this.style,
  });

  /// The avatars; the group gives them their size and their shape.
  final List<Widget> children;

  /// The most that show; the rest become a number after them.
  final int? max;

  /// How wide each is, as an [AntAvatar.size].
  final AntSize size;

  /// How wide each is, where [size] does not fit.
  final double? dimension;

  /// Whether they are rounded squares.
  final bool square;

  /// What a screen reader says in place of them all.
  final String? semanticLabel;

  /// Its look over [AntThemeData.avatarStyle]: the edge between them
  /// ([AntStyle.sideColor]) and the number.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(
      context,
      [style, AntTheme.of(context).avatarStyle],
      const {},
      size: size,
    );
    final side = dimension ?? _side(part);
    final most = max;
    final rest = most == null ? 0 : math.max(0, children.length - most);
    final shown = [
      ...children.take(children.length - rest),
      if (rest > 0)
        AntAvatar(
          style: style,
          initials:
              '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
        ),
    ];
    final step = side - part.metrics.xs;
    final corners = BorderRadius.circular(
      square ? (part.isMobile ? part.corners.base : part.radius) : side / 2,
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: side,
        width: side + step * math.max(0, shown.length - 1),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (i, avatar) in shown.indexed)
              PositionedDirectional(
                start: step * i,
                top: 0,
                width: side,
                height: side,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  // An edge in the card's colour parts it from the one before.
                  decoration: BoxDecoration(
                    borderRadius: corners,
                    border: Border.all(
                      color: part.look.sideColor ?? part.colors.container,
                    ),
                  ),
                  child: _Grouped(
                    size: size,
                    dimension: dimension,
                    square: square,
                    child: avatar,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('max', max, defaultValue: null))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// A phone's are as large as a row with two lines asks for.
double _side(AntPart part) => !part.isMobile
    ? part.height
    : switch (part.size) {
        AntSize.small => 32,
        AntSize.middle => 44,
        AntSize.large => 56,
      };

// Tells the avatars of a group their size.
class _Grouped extends InheritedWidget {
  const _Grouped({
    required this.size,
    required this.dimension,
    required this.square,
    required super.child,
  });

  final AntSize size;
  final double? dimension;
  final bool square;

  static _Grouped? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Grouped>();

  @override
  bool updateShouldNotify(_Grouped old) =>
      old.size != size || old.dimension != dimension || old.square != square;
}
