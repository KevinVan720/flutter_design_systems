import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/palette.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A round picture of a person. Without a picture it shows [initials], and
/// without those an icon.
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
  /// An avatar with a picture or [initials].
  const SpectrumAvatar({
    super.key,
    this.child,
    this.initials,
    this.hue,
    this.size = 24,
    this.semanticLabel,
    this.style,
  });

  /// The picture, which fills the circle.
  final Widget? child;

  /// One or two letters, shown when there is no picture.
  final String? initials;

  /// The colour behind the [initials]; grey when null.
  final SpectrumHue? hue;

  /// The width and height.
  final double size;

  /// The name of the person for a screen reader. Leave it out when the name is
  /// beside the avatar.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.avatarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `textStyle`
  /// and `borderRadius`.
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

/// The avatars of several people, partly on top of each other, with "+3" for
/// the rest.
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
  /// A group of the avatars [children].
  const SpectrumAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = 24,
    this.labelText,
    this.semanticLabel,
    this.style,
  });

  /// The avatars. Give each of them the same size as [size].
  final List<Widget> children;

  /// The most avatars to show; null shows all.
  final int? max;

  /// The width and height of an avatar.
  final double size;

  /// A text after the avatars, such as the number of people.
  final String? labelText;

  /// The name for a screen reader, instead of those of the avatars.
  final String? semanticLabel;

  /// The style of the circle with the number, over
  /// [SpectrumThemeData.avatarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `borderRadius`.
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
