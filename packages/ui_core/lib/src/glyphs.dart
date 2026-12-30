/// The icons of a design system, by what they mean ([RawGlyphs]).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What an icon means, such as back, close or a check mark; [RawGlyphs] holds
/// the icon for it.
///
/// A design system can add its own. Make them `const`, because only the same
/// constant is equal.
///
/// ```dart
/// const RawGlyph('appliance.lamp')
/// ```
///
/// {@category Styles & themes}
@immutable
final class RawGlyph {
  /// A meaning called [name].
  const RawGlyph(this.name, {this.directional = false});

  /// The name, for error messages.
  final String name;

  /// Whether the icon points along the reading direction, such as a back arrow.
  /// It is then mirrored in right-to-left languages, so give the left-to-right
  /// one.
  final bool directional;

  /// Back: an arrow to the start.
  static const back = RawGlyph('back', directional: true);

  /// Forward: an arrow to the end.
  static const forward = RawGlyph('forward', directional: true);

  /// Close: a cross.
  static const close = RawGlyph('close');

  /// A menu: three lines.
  static const menu = RawGlyph('menu');

  /// More: three dots.
  static const more = RawGlyph('more');

  /// Expand: an arrow down.
  static const expand = RawGlyph('expand');

  /// Collapse: an arrow up.
  static const collapse = RawGlyph('collapse');

  /// The arrow of a dropdown.
  static const dropdown = RawGlyph('dropdown');

  /// An arrow to the start, such as for the page before.
  static const chevronStart = RawGlyph('chevronStart', directional: true);

  /// An arrow to the end, such as for the next page.
  static const chevronEnd = RawGlyph('chevronEnd', directional: true);

  /// A check mark.
  static const check = RawGlyph('check');

  /// The dash of a checkbox that is neither checked nor unchecked.
  static const indeterminate = RawGlyph('indeterminate');

  /// Search: a magnifying glass.
  static const search = RawGlyph('search');

  /// Clears a field.
  static const clear = RawGlyph('clear');

  /// A calendar.
  static const calendar = RawGlyph('calendar');

  /// A clock.
  static const clock = RawGlyph('clock');

  /// Shows a hidden password.
  static const reveal = RawGlyph('reveal');

  /// Hides a password.
  static const conceal = RawGlyph('conceal');

  /// A column sorted with the smallest first.
  static const sortAscending = RawGlyph('sortAscending');

  /// A column sorted with the largest first.
  static const sortDescending = RawGlyph('sortDescending');

  /// A column that can be sorted, but isn't.
  static const sortable = RawGlyph('sortable');

  /// The handle to drag a row.
  static const dragHandle = RawGlyph('dragHandle');

  /// Add: a plus.
  static const add = RawGlyph('add');

  /// Remove: a minus.
  static const remove = RawGlyph('remove');

  /// Uploads a file.
  static const upload = RawGlyph('upload');

  /// Something is loading.
  static const busy = RawGlyph('busy');

  /// Information.
  static const info = RawGlyph('info');

  /// Success.
  static const success = RawGlyph('success');

  /// A warning.
  static const warning = RawGlyph('warning');

  /// An error.
  static const error = RawGlyph('error');

  /// All of the above, which a design system should have an icon for.
  static const List<RawGlyph> values = [
    back,
    forward,
    close,
    menu,
    more,
    expand,
    collapse,
    dropdown,
    chevronStart,
    chevronEnd,
    check,
    indeterminate,
    search,
    clear,
    calendar,
    clock,
    reveal,
    conceal,
    sortAscending,
    sortDescending,
    sortable,
    dragHandle,
    add,
    remove,
    upload,
    busy,
    info,
    success,
    warning,
    error,
  ];

  @override
  String toString() => 'RawGlyph($name)';
}

// A role drawn as characters ([RawGlyphs.text]).
@immutable
class _TextGlyph {
  const _TextGlyph(this.text, this.style);

  final String text;
  final TextStyle? style;

  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    var size = icon.size ?? 24;
    if (icon.applyTextScaling ?? false) {
      size = MediaQuery.textScalerOf(context).scale(size);
    }
    var color = icon.color ?? const Color(0xFF000000);
    final opacity = icon.opacity ?? 1;
    if (opacity != 1) color = color.withValues(alpha: color.a * opacity);
    final own = style ?? const TextStyle();
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          textScaler: TextScaler.noScaling,
          style: own.copyWith(
            color: own.color ?? color,
            fontSize: own.fontSize ?? size,
            height: own.height ?? 1,
          ),
        ),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _TextGlyph && other.text == text && other.style == style;

  @override
  int get hashCode => Object.hash(text, style);

  @override
  String toString() => "'$text'";
}

/// The icons of a design system, by what they mean ([RawGlyph]).
///
/// An app can replace some of them with [merge]. Icons take the size and colour
/// of the [IconTheme], as an [Icon] does, and a screen reader skips them.
///
/// ```dart
/// RawGlyphs({RawGlyph.close: (context) => const Text('×')})
///     .merge(RawGlyphs.text(const {RawGlyph.check: '✓'}))
/// ```
///
/// {@category Styles & themes}
@immutable
class RawGlyphs with Diagnosticable {
  /// Icons drawn by widgets, one builder for each.
  const RawGlyphs([Map<RawGlyph, WidgetBuilder> builders = const {}])
    : _drawn = builders;

  /// Icons from an icon font.
  ///
  /// ```dart
  /// const RawGlyphs.icons({
  ///   RawGlyph.close: IconData(0xe16a, fontFamily: 'MaterialIcons'),
  /// })
  /// ```
  const RawGlyphs.icons(Map<RawGlyph, IconData> icons) : _drawn = icons;

  /// Icons drawn as text, such as `>` and `x` in a terminal, in [style]. They
  /// take the size and colour of the [IconTheme] unless [style] has its own.
  ///
  /// ```dart
  /// RawGlyphs.text(const {
  ///   RawGlyph.close: 'x',
  ///   RawGlyph.chevronEnd: '>',
  /// }, style: const TextStyle(fontFamily: 'monospace'))
  /// ```
  factory RawGlyphs.text(Map<RawGlyph, String> glyphs, {TextStyle? style}) =>
      RawGlyphs._({
        for (final MapEntry(:key, :value) in glyphs.entries)
          key: _TextGlyph(value, style),
      });

  const RawGlyphs._(this._drawn);

  /// No icons.
  static const RawGlyphs empty = RawGlyphs();

  // A role's builder (WidgetBuilder), icon (IconData) or characters
  // (_TextGlyph).
  final Map<RawGlyph, Object> _drawn;

  /// What it has icons for.
  Iterable<RawGlyph> get roles => _drawn.keys;

  /// Whether it has an icon for [glyph].
  bool has(RawGlyph glyph) => _drawn.containsKey(glyph);

  /// Builds the icon for [glyph], in the size and colour of the [IconTheme]. It
  /// is mirrored in right-to-left languages if [RawGlyph.directional] is true.
  ///
  /// An icon that is missing throws an assertion error in debug mode, and
  /// leaves an empty space otherwise.
  Widget build(BuildContext context, RawGlyph glyph) {
    final drawn = _drawn[glyph];
    assert(
      drawn != null,
      'This RawGlyphs has no ${glyph.name} glyph. Give the role a builder '
      '(RawGlyphs({RawGlyph.${glyph.name}: ...})) and merge it into the '
      "look's set.",
    );
    return Builder(
      builder: (context) {
        final rtl =
            glyph.directional &&
            Directionality.maybeOf(context) == TextDirection.rtl;
        Widget child = switch (drawn) {
          // The mirror is the set's: an icon that mirrors on its own is
          // drawn left to right here, so it flips once.
          final IconData icon when glyph.directional => Directionality(
            textDirection: TextDirection.ltr,
            child: Icon(icon),
          ),
          final IconData icon => Icon(icon),
          final _TextGlyph text => Directionality(
            textDirection: TextDirection.ltr,
            child: text.build(context),
          ),
          final WidgetBuilder builder => builder(context),
          _ => SizedBox.square(dimension: IconTheme.of(context).size ?? 24),
        };
        if (rtl) child = Transform.flip(flipX: true, child: child);
        return ExcludeSemantics(child: child);
      },
    );
  }

  /// A copy with the icons of [other] added or replaced.
  RawGlyphs merge(RawGlyphs? other) {
    if (other == null || other._drawn.isEmpty) return this;
    if (_drawn.isEmpty) return other;
    return RawGlyphs._({..._drawn, ...other._drawn});
  }

  /// [a] in the first half of [t], then [b].
  static RawGlyphs lerp(RawGlyphs a, RawGlyphs b, double t) => t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawGlyphs &&
          other.runtimeType == runtimeType &&
          mapEquals(other._drawn, _drawn);

  @override
  int get hashCode => Object.hashAllUnordered(
    _drawn.entries.map((e) => Object.hash(e.key, e.value)),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      IterableProperty<String>('roles', _drawn.keys.map((g) => g.name)),
    );
  }
}
