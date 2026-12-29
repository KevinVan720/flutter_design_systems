import 'dart:math' show max, min;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCornerScale, RawShapeRanges;

/// One setting of a design system that the documentation lets a reader change
/// while its app runs. [T] is what the design system's app takes: its theme.
///
/// It has no default of its own: [read] takes the value from the theme, so a
/// style sets it by itself. A value is written as an address has it.
@immutable
sealed class LookSetting<T> {
  const LookSetting({
    required this.id,
    required this.name,
    this.note,
    this.where,
    this.goneWith,
  });

  /// Its name in an address, in letters alone: `wobble-40`.
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// One short line under it: what it leaves as it is, or what goes with it.
  final String? note;

  /// Where it is seen, if a page seldom shows it, in a line of its own. A
  /// component's page has no need of it: it shows only what is seen there.
  final String? where;

  /// The setting, by its id, and its value with which this one does nothing and
  /// goes away: a pattern's size with no pattern.
  final (String id, String value)? goneWith;

  /// Every value it can have. The first and the last are its ends; all are
  /// something an app could ship.
  List<String> get values;

  /// The value in a theme.
  String read(T theme);

  /// The theme with the value.
  T set(T theme, String value);

  /// What [set] does as an app writes it: each parameter, by its path in the
  /// theme, and what it is given: `{'effects.wobble': '0.4'}`.
  Map<String, String> code(T theme, String value);
}

/// A slider.
final class LookSlider<T> extends LookSetting<T> {
  const LookSlider({
    required super.id,
    required super.name,
    required this.from,
    required this.to,
    required this.step,
    required this._read,
    required this._set,
    required this._code,
    this.unit = '',
    this.first,
    this.last,
    super.note,
    super.where,
    super.goneWith,
  });

  final double from, to, step;

  /// What stands after a value: ` px`, `%`.
  final String unit;

  /// The words that stand for the first and the last value.
  final String? first, last;

  final double Function(T theme) _read;
  final T Function(T theme, double value) _set;
  final Map<String, String> Function(T theme, double value) _code;

  @override
  List<String> get values => [
    for (var i = 0; from + i * step <= to + step / 2; i++)
      shortNumber(from + i * step),
  ];

  @override
  String read(T theme) => shortNumber(_read(theme));

  @override
  T set(T theme, String value) => switch (double.tryParse(value)) {
    final value? when value.isFinite => _set(theme, value.clamp(from, to)),
    _ => theme,
  };

  @override
  Map<String, String> code(T theme, String value) =>
      _code(theme, double.parse(value));
}

/// A switch.
final class LookSwitch<T> extends LookSetting<T> {
  const LookSwitch({
    required super.id,
    required super.name,
    required this._read,
    required this._set,
    required this._code,
    super.note,
    super.where,
    super.goneWith,
  });

  final bool Function(T theme) _read;
  final T Function(T theme, bool on) _set;
  final Map<String, String> Function(T theme, bool on) _code;

  @override
  List<String> get values => const ['off', 'on'];

  @override
  String read(T theme) => _read(theme) ? 'on' : 'off';

  @override
  T set(T theme, String value) =>
      values.contains(value) ? _set(theme, value == 'on') : theme;

  @override
  Map<String, String> code(T theme, String value) =>
      _code(theme, value == 'on');
}

/// One of two to six things by name.
final class LookChoice<T> extends LookSetting<T> {
  const LookChoice({
    required super.id,
    required super.name,
    required this.options,
    required this._read,
    required this._set,
    required this._code,
    super.note,
    super.where,
    super.goneWith,
  });

  /// Each value, in letters alone, with its name as a person reads it.
  final Map<String, String> options;

  final String Function(T theme) _read;
  final T Function(T theme, String value) _set;
  final Map<String, String> Function(T theme, String value) _code;

  @override
  List<String> get values => [...options.keys];

  @override
  String read(T theme) => _read(theme);

  @override
  T set(T theme, String value) =>
      options.containsKey(value) ? _set(theme, value) : theme;

  @override
  Map<String, String> code(T theme, String value) => _code(theme, value);
}

/// What stands behind the design system while a reader changes it, the first of
/// [options] by itself. It is no part of the theme or of its code: the app reads
/// it from [LookAdjustments]. With the first change of another setting the page
/// goes to [shows], over which one sees it.
final class LookGround<T> extends LookSetting<T> {
  const LookGround({
    required super.id,
    required super.name,
    required this.options,
    required this.shows,
    super.note,
  });

  /// Each ground, in letters alone, with its name as a person reads it.
  final Map<String, String> options;

  /// One of [options].
  final String shows;

  @override
  List<String> get values => [...options.keys];

  @override
  String read(T theme) => options.keys.first;

  @override
  T set(T theme, String value) => theme;

  @override
  Map<String, String> code(T theme, String value) => const {};
}

/// An object in the code of a [LookSetting] that is made anew, because its
/// class has no `copyWith`.
@immutable
class LookObject {
  const LookObject(this.call, {this.given = const {}, this.after = ''});

  /// How it is called: `GlassStyle`, `ExpressiveThemeData.from`.
  final String call;

  /// What it is given beside what was changed, by the parameters' names.
  final Map<String, String> given;

  /// What the theme takes of it, where that isn't all: `.colors`.
  final String after;
}

/// The settings of a design system the documentation offers.
@immutable
class LookSettings<T> {
  const LookSettings(this.all, {this.compact, this.objects});

  /// In the order they stand.
  final List<LookSetting<T>> all;

  /// The compact density in code, where the design system has one.
  final String? compact;

  /// The objects of a theme that are made anew, by their path; every other is
  /// `theme.<path>.copyWith`.
  final Map<String, LookObject> Function(T theme)? objects;

  /// [theme] with [values], by the settings' ids.
  T apply(T theme, Map<String, String> values) {
    var changed = theme;
    for (final setting in all) {
      if (values[setting.id] case final value?) {
        changed = setting.set(changed, value);
      }
    }
    return changed;
  }

  /// [theme] with what the page round the app has changed ([LookAdjustments]).
  T on(BuildContext context, T theme) =>
      apply(theme, LookAdjustments.of(context));
}

/// What a reader has changed on the page round the app, for the design
/// system's theme below.
class LookAdjustments extends InheritedWidget {
  const LookAdjustments({
    required this.values,
    required super.child,
    super.key,
  });

  /// The changed settings alone, by their ids.
  final Map<String, String> values;

  static Map<String, String> of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LookAdjustments>()?.values ??
      const {};

  /// The values of an address: `corner-12_pattern-dots`.
  static Map<String, String> parse(String? text) => {
    for (final part in (text ?? '').split('_'))
      if (part.indexOf('-') case final at when at > 0)
        part.substring(0, at): part.substring(at + 1),
  };

  @override
  bool updateShouldNotify(LookAdjustments old) =>
      !mapEquals(values, old.values);
}

/// [own], a theme's corners, with the corner of [step] at [value]: every step
/// goes along. Down to 0 they shrink alike. Upwards each grows as much, to the
/// end of its range in [ranges]; one above [step] never stays under it, and one
/// that is past its range already stays. [extraSmall] is that step's end where
/// its range's would make a tick box round.
RawCornerScale cornersAt(
  RawCornerScale own,
  double value, {
  required RawCorner step,
  required RawShapeRanges ranges,
  double? extraSmall,
}) {
  final from = own.radius(step);
  double at(RawCorner corner, double most) {
    final radius = own.radius(corner);
    if (corner == step) return value;
    if (value <= from) {
      return from == 0
          ? radius
          : (radius * value / from * 2).roundToDouble() / 2;
    }
    final end = [
      radius,
      most,
      if (corner.index > step.index) value,
    ].reduce(max);
    return min(radius + value - from, end);
  }

  return own.copyWith(
    extraSmall: at(RawCorner.extraSmall, extraSmall ?? ranges.extraSmall.max),
    small: at(RawCorner.small, ranges.small.max),
    medium: at(RawCorner.medium, ranges.medium.max),
    large: at(RawCorner.large, ranges.large.max),
    extraLarge: at(RawCorner.extraLarge, ranges.extraLarge.max),
  );
}

/// [corners] as an app writes them at [path] in its theme.
Map<String, String> cornersCode(String path, RawCornerScale corners) => {
  '$path.extraSmall': shortNumber(corners.extraSmall),
  '$path.small': shortNumber(corners.small),
  '$path.medium': shortNumber(corners.medium),
  '$path.large': shortNumber(corners.large),
  '$path.extraLarge': shortNumber(corners.extraLarge),
};

/// [value] without zeros at its end: 12, 0.5.
String shortNumber(double value) =>
    value.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
