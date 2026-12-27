import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Someone's face, or an agent's mark, in a disc.
///
/// Without a picture it shows [initials] on a tint of [hue]; without those a
/// person's outline.
///
/// ```dart
/// SpectrumAvatar(
///   semanticLabel: 'Ada Lovelace',
///   child: Image.network(ada.picture, fit: BoxFit.cover),
/// )
/// ```
///
/// {@category Containers}
class SpectrumAvatar extends StatelessWidget {
  /// A disc with a picture ([child]) or [initials].
  const SpectrumAvatar({
    super.key,
    this.child,
    this.initials,
    this.hue,
    this.size = 24,
    this.semanticLabel,
    this.style,
  });

  /// The picture; it fills the disc.
  final Widget? child;

  /// One or two letters, where there is no picture.
  final String? initials;

  /// The tint under the [initials]; grey when null.
  final SpectrumHue? hue;

  /// How wide it is.
  final double size;

  /// Whose it is, for a screen reader. Where the name stands beside it, leave
  /// it out.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.avatarStyle]: the ground, the letters and
  /// the corner.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).avatarStyle,
    ], const {});
    final c = part.colors;
    final own = hue;
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(size / 2);
    final letters = initials;
    final ink = part.ink(own == null ? c.body : c.gray[1000]);
    return Semantics(
      image: semanticLabel != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: ClipRRect(
          borderRadius: corners,
          child: ColoredBox(
            color:
                part.look.backgroundColor ??
                (own == null ? c.gray[200] : c.palette[own][300]),
            child:
                child ??
                Center(
                  child: letters == null
                      ? SpectrumIcon(
                          SpectrumIcons.user,
                          size: size * 0.6,
                          color: part.iconInk(c.subdued),
                          applyTextScaling: false,
                        )
                      : MediaQuery.withNoTextScaling(
                          child: ConstrainedBox(
                            // In a group the next one covers a quarter.
                            constraints: BoxConstraints(
                              maxWidth: _Grouped.of(context)
                                  ? size / 2 - 2
                                  : size,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                letters,
                                // A plus stands before its number everywhere.
                                textDirection: letters.startsWith('+')
                                    ? TextDirection.ltr
                                    : null,
                                maxLines: 1,
                                softWrap: false,
                                style: part
                                    .text(spectrumWeight(part.words, 700), ink)
                                    .copyWith(fontSize: size * 0.4, height: 1),
                              ),
                            ),
                          ),
                        ),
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
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(EnumProperty<SpectrumHue>('hue', hue, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// Several [SpectrumAvatar]s over one another: who works on something.
///
/// ```dart
/// SpectrumAvatarGroup(
///   semanticLabel: 'Ada, Mia and Leo',
///   children: [for (final p in people) SpectrumAvatar(initials: p.initials)],
/// )
/// ```
///
/// {@category Containers}
class SpectrumAvatarGroup extends StatelessWidget {
  /// The discs [children].
  const SpectrumAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = 24,
    this.labelText,
    this.semanticLabel,
    this.style,
  });

  /// The avatars, each [size] wide.
  final List<Widget> children;

  /// The most that show; the rest become a number.
  final int? max;

  /// How wide each is.
  final double size;

  /// Words after them: how many there are.
  final String? labelText;

  /// What a screen reader says in place of them all.
  final String? semanticLabel;

  /// Its look over [SpectrumThemeData.avatarStyle]: the disc with the number.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final most = max;
    final shown = most == null || children.length <= most
        ? children
        : children.sublist(0, most);
    final rest = children.length - shown.length;
    final others =
        '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}';
    final all = [
      ...shown,
      if (rest > 0) SpectrumAvatar(initials: others, size: size, style: style),
    ];
    final theme = SpectrumTheme.of(context);
    final step = size * 3 / 4;
    final row = SizedBox(
      height: size,
      width: size + step * math.max(0, all.length - 1),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (i, avatar) in all.indexed)
            PositionedDirectional(
              start: step * i,
              top: 0,
              width: size,
              height: size,
              child: DecoratedBox(
                // A thin edge in the page's colour parts it from the one before.
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colors.base,
                    width: size >= 64 ? 2 : 1,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                ),
                child: _Grouped(child: avatar),
              ),
            ),
        ],
      ),
    );
    final words = labelText;
    final ui = theme.textTheme.ui;
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: words == null
          ? row
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                row,
                Flexible(
                  child: Text(
                    words,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: switch (size) {
                      < 20 => ui.xs,
                      < 24 => ui.s,
                      < 28 => ui.m,
                      < 32 => ui.l,
                      < 36 => ui.xl,
                      < 40 => ui.xxl,
                      _ => ui.xxxl,
                    },
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// Marks the avatars of a group, which lie over one another.
class _Grouped extends InheritedWidget {
  const _Grouped({required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_Grouped>() != null;

  @override
  bool updateShouldNotify(_Grouped old) => false;
}
