import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../localizations.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

/// A round picture of a person, or the initials of their [name].
///
/// ```dart
/// CivicAvatar(name: 'Ana Ruiz')
/// ```
class CivicAvatar extends StatelessWidget {
  /// The avatar of [name].
  const CivicAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.style,
  }) : assert(size > 0);

  /// The name, also for a screen reader. The initials are the first letters of
  /// its first and last word.
  final String name;

  /// The picture; the initials are shown when it is null, loading or can't be
  /// loaded.
  final ImageProvider? image;

  /// The width and height.
  final double size;

  /// Its style, over [CivicThemeData.avatarStyle].
  ///
  /// Doesn't use `edge` and `iconSize`.
  final CivicStyle? style;

  /// The initials of [name]: "AR" for "Ana Ruiz".
  static String initialsOf(String name, {Locale? locale}) {
    final words = name.trim().split(RegExp(r'\s+'))
      ..removeWhere((w) => w.isEmpty);
    if (words.isEmpty) return '';
    String first(String w) => String.fromCharCodes(w.runes.take(1));
    final a = upperCaseFor(first(words.first), locale);
    return words.length == 1 ? a : a + upperCaseFor(first(words.last), locale);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.avatarStyle], const {});
    // An app's size and outline as given (its style's fixedSize wins over
    // [size]); Civic's is a circle [size] round.
    final box = civicAskedSize(so, Size.square(size));
    final dimension = box.shortestSide;
    final initials = Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              EdgeInsets.all(dimension / 8),
          // The initials grow with the reader's text until they fill the
          // circle, which keeps its size in the layout.
          child: Text(
            initialsOf(name, locale: Localizations.maybeLocaleOf(context)),
            style: _letters(
              context,
              so,
              dimension,
            ).copyWith(color: so.foregroundColor ?? t.textPrimary),
          ),
        ),
      ),
    );
    final picture = image;
    return Semantics(
      image: true,
      label: name,
      excludeSemantics: true,
      child: SizedBox.fromSize(
        size: box,
        child: _outlined(
          context,
          so,
          ColoredBox(
            color: so.backgroundColor ?? Color.lerp(t.surface, t.action, 0.14)!,
            child: picture == null
                ? initials
                : Image(
                    image: picture,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    frameBuilder: (context, child, frame, loaded) =>
                        loaded || frame != null ? child : initials,
                    errorBuilder: (context, error, stack) => initials,
                  ),
          ),
        ),
      ),
    );
  }

  // The initials on a face [dimension] across, before the reader's text size.
  static TextStyle _letters(
    BuildContext context,
    RawStyleOf so,
    double dimension,
  ) => context.civicText.label
      .copyWith(fontSize: dimension * 0.4, height: 1)
      .merge(so.textStyle);

  // [face] clipped round, or to an app's outline, its side ringed round it
  // and its shadows under it.
  static Widget _outlined(BuildContext context, RawStyleOf so, Widget face) =>
      !civicGivesOutline(so) && so.side == null && so.shadows == null
      ? ClipOval(child: face)
      : civicOutlined(context, so, face, own: const CircleBorder());

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The avatars of several people, partly on top of each other, with "+3" for
/// the rest.
///
/// ```dart
/// CivicAvatarGroup(names: ['Ana Ruiz', 'Ben Okafor', 'Chi Lee', 'Dev Rao'])
/// ```
class CivicAvatarGroup extends StatelessWidget {
  /// The avatars of [names].
  const CivicAvatarGroup({
    super.key,
    required this.names,
    this.images = const {},
    this.max = 3,
    this.total,
    this.size = 32,
    this.othersLabel,
    this.style,
  }) : assert(max > 0 && size > 0);

  /// The names, in order.
  final List<String> names;

  /// The pictures by name; a name without one shows its initials.
  final Map<String, ImageProvider> images;

  /// How many avatars are shown before "+3".
  final int max;

  /// The number of people when it is more than [names]; the number of [names]
  /// when null.
  final int? total;

  /// The width and height of an avatar.
  final double size;

  /// The name for a screen reader, from the shown names and the number of
  /// others; when null, such as "Ana Ruiz, Ben Okafor and 3 others".
  final String Function(List<String> shown, int others)? othersLabel;

  /// The style of the avatars, over [CivicThemeData.avatarStyle].
  ///
  /// Doesn't use `edge` and `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.avatarStyle], const {});
    final shown = names.take(max).toList();
    final count = total ?? names.length;
    final others = (count - shown.length).clamp(0, count);
    final words =
        othersLabel?.call(shown, others) ??
        CivicLocalizations.of(context).avatarsLabel(shown, others);
    const ring = 2.0;
    Widget ringed(Widget child) => DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: t.background, width: ring),
      ),
      child: Padding(padding: const EdgeInsets.all(ring), child: child),
    );
    // An eighth of each round lies under the next, less where the next would
    // reach its initials, so every one stays readable.
    final letters = CivicAvatar._letters(context, so, size);
    final scaler = MediaQuery.textScalerOf(context);
    // They shrink to the round with the space at their sides.
    final aside =
        so.padding(Directionality.of(context))?.horizontal ?? size / 4;
    final step = avatarGroupStep(
      context,
      step: size * 0.875,
      size: size,
      ring: ring,
      initials: [
        for (final (i, n) in shown.indexed)
          if ((others > 0 || i < shown.length - 1) && images[n] == null)
            (
              CivicAvatar.initialsOf(
                n,
                locale: Localizations.maybeLocaleOf(context),
              ),
              letters.copyWith(fontSize: scaler.scale(letters.fontSize!)),
            ),
      ],
      drawnWidth: (width) => width * math.min(1, size / (width + aside)),
    );
    final outer = size + 2 * ring;
    final pieces = [
      for (final n in shown)
        ringed(
          CivicAvatar(name: n, image: images[n], size: size, style: style),
        ),
      if (others > 0)
        ringed(
          SizedBox.square(
            dimension: size,
            child: ClipOval(
              child: ColoredBox(
                color: so.backgroundColor ?? t.textPrimary,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(CivicSpacing.s2),
                      child: Text(
                        '+${RawWidgetsLocalizations.of(context).formatDecimal(others)}',
                        // "+2" in either direction.
                        textDirection: TextDirection.ltr,
                        textScaler: TextScaler.noScaling,
                        style: context.civicText.label.copyWith(
                          fontSize: size * 0.38,
                          height: 1,
                          color: so.foregroundColor ?? t.background,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    return Semantics(
      label: words,
      excludeSemantics: true,
      child: SizedBox(
        width: pieces.isEmpty ? 0 : outer + step * (pieces.length - 1),
        height: outer,
        child: Stack(
          children: [
            for (final (i, p) in pieces.indexed)
              PositionedDirectional(start: step * i, top: 0, child: p),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('names', names))
      ..add(IntProperty('max', max, defaultValue: 3))
      ..add(IntProperty('total', total, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 32))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
