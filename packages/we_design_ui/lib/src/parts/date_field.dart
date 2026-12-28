import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'chooser.dart';
import 'common.dart';
import 'day_panel.dart';
import 'field.dart';
import 'time_wheels.dart';
import 'well.dart';

/// A time of day, an hour and a minute.
///
/// {@category Inputs}
typedef WeTimeOfDay = RawTimeOfDay;

/// A field a date is typed in, a day, a month and a year in the reader's own
/// order.
///
/// Digits fill it from part to part; the arrow keys change the part they are
/// on. Its button opens a calendar.
///
/// ```dart
/// WeDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class WeDateField extends StatelessWidget {
  /// A field for the day [value].
  const WeDateField({
    super.key,
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.style,
  });

  /// The day; null while the field is not filled.
  final DateTime? value;

  /// Called with the day once it is whole, or null when a part is taken away;
  /// null turns the field off.
  final ValueChanged<DateTime?>? onChanged;

  /// The first day it takes.
  final DateTime? firstDate;

  /// The last day it takes.
  final DateTime? lastDate;

  /// Its name, before what is in it.
  final String? labelText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Its look over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    final first = _firstOfDate(context, words, value);
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      inside: true,
      child: weDayChooser(
        title: labelText ?? semanticLabel ?? words.datePickerHelpText,
        value: value,
        firstDate: firstDate ?? DateTime(1900),
        lastDate: lastDate ?? DateTime(2100, 12, 31),
        onChanged: onChanged,
        fieldBuilder: (context, {required isOpen, required open}) =>
            RawDateField(
              value: value,
              onChanged: onChanged,
              firstDate: firstDate,
              lastDate: lastDate,
              semanticLabel: semanticLabel ?? labelText,
              frameBuilder: (context, states, segments) => weSegmentWell(
                context,
                layers,
                segments,
                icon: WeIcons.calendar,
                iconLabel: words.datePickerHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                first: first.text,
              ),
              literalBuilder: (context, literal) =>
                  weDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) => weDateSegment(
                context,
                layers,
                segment,
                enabled: enabled,
                first: value == null ? null : first.type,
              ),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A field a time is typed in: the hours, the minutes and, with
/// [showSeconds], the seconds. Its button opens wheels to turn.
///
/// ```dart
/// WeTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class WeTimeField extends StatelessWidget {
  /// A field for the time [value].
  const WeTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.showSeconds = false,
    this.alwaysUse24HourFormat,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.semanticLabel,
    this.style,
  });

  /// The time; null while the field is not filled.
  final WeTimeOfDay? value;

  /// Called with the time once it is whole, or null when a part is taken away;
  /// null turns the field off.
  final ValueChanged<WeTimeOfDay?>? onChanged;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether the hours go to 24; as the device has it when null.
  final bool? alwaysUse24HourFormat;

  /// Its name, before what is in it.
  final String? labelText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Its look over [WeThemeData.textFieldStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = onChanged != null;
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      inside: true,
      child: WeChooser(
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        spreads: true,
        builder: (context, close) => WeTimeWheels(
          initialValue: value,
          showSeconds: showSeconds,
          alwaysUse24HourFormat: long,
          onCancel: close,
          onCommit: (next) {
            close();
            onChanged?.call(next);
          },
        ),
        fieldBuilder: (context, {required isOpen, required open}) =>
            RawTimeField(
              value: value,
              onChanged: onChanged,
              showSeconds: showSeconds,
              alwaysUse24HourFormat: long,
              semanticLabel: semanticLabel ?? labelText,
              frameBuilder: (context, states, segments) => weSegmentWell(
                context,
                layers,
                segments,
                icon: WeIcons.time,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                first: weFirstOfTime(context, words, value, long: long),
              ),
              literalBuilder: (context, literal) =>
                  weDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  weDateSegment(context, layers, segment, enabled: enabled),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<WeTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// The part of a date that stands first in its field, and what it is as wide as.
({RawDateSegmentType type, String text}) _firstOfDate(
  BuildContext context,
  RawWidgetsLocalizations words,
  DateTime? value,
) {
  final pattern = words.dateFieldPattern;
  final parts = RegExp('y+|M+|d+').allMatches(pattern).toList();
  var at = 0;
  if (Directionality.of(context) == TextDirection.rtl) {
    // Figures with a plain sign between them run left to right in any language,
    // so from right to left the last of them stands first.
    while (at + 1 < parts.length &&
        RegExp(r'^[./,:-]$')
            .hasMatch(pattern.substring(parts[at].end, parts[at + 1].start))) {
      at++;
    }
  }
  final letters = parts[at][0]!;
  final (type, empty, figure) = switch (letters[0]) {
    'y' => (
      RawDateSegmentType.year,
      words.dateFieldYearPlaceholder,
      value?.year,
    ),
    'M' => (
      RawDateSegmentType.month,
      words.dateFieldMonthPlaceholder,
      value?.month,
    ),
    _ => (RawDateSegmentType.day, words.dateFieldDayPlaceholder, value?.day),
  };
  return (
    type: type,
    text: figure == null
        ? empty
        : '0' * math.max(letters.length.clamp(1, 2), '$figure'.length),
  );
}

/// What the first part of a time field that shows [value] is as wide as. Not
/// exported.
String weFirstOfTime(
  BuildContext context,
  RawWidgetsLocalizations words,
  WeTimeOfDay? value, {
  required bool long,
}) {
  // The figures run left to right in any language, so from right to left the
  // minutes stand first.
  if (Directionality.of(context) == TextDirection.rtl) return '00';
  final pattern = words.timeFieldPattern(alwaysUse24HourFormat: long);
  if (pattern.startsWith('a')) return words.anteMeridiemAbbreviation;
  if (value == null || !RegExp('^[hHkK](?![hHkK])').hasMatch(pattern)) {
    return '00';
  }
  final hour = long ? value.hour : (value.hour + 11) % 12 + 1;
  return hour < 10 ? '0' : '00';
}

/// The box round the parts of a date or a time, the first of which is as wide
/// as [first]. Not exported.
Widget weSegmentWell(
  BuildContext context,
  List<WeStyle?> layers,
  Widget segments, {
  WeIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
  String first = '00',
}) {
  final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
  // The first part's words stand where a field's do, whatever room to hit the
  // part has round it.
  final painter = TextPainter(
    text: TextSpan(
      text: first.replaceAll(
        '0',
        RawWidgetsLocalizations.of(context).formatDecimal(0),
      ),
      style: DefaultTextStyle.of(context).style
          .merge(_segmentText(part, part.colors.ink)),
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final target = RawTapTargets.of(context).sizeOn().width;
  final one = first.length == 1, pointed = _isPointed(context);
  // A part has 3 round its words, as [weDateSegment] sets them.
  final double inset = one && !pointed ? 6 : 3;
  final box = math.max(one && !pointed ? 24 : 0, painter.width + inset + 3);
  painter.dispose();
  final room = math.max(0, target - box);
  final before = inset + (one && pointed ? room : room / 2);
  final under = weNameIsOver(context);
  return WeWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    writes: true,
    whole: true,
    lead: before,
    padding: EdgeInsetsDirectional.fromSTEB(
      weSide,
      under ? 0 : 1,
      icon == null ? weSide : weKeySide(context),
      1,
    ),
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: segments,
          ),
        ),
        if (icon != null) ...[
          const SizedBox(width: 8),
          WeFieldButton(
            icon: WeIcon(icon),
            semanticLabel: iconLabel!,
            onPressed: enabled ? onOpen : null,
          ),
        ],
      ],
    ),
  );
}

// Whether a pointer picks the parts, and not a finger, which needs more room.
bool _isPointed(BuildContext context) =>
    RawTapTargets.of(context).inputOn() != RawInput.touch;

TextStyle _segmentText(WePart part, Color ink) => part.text(
  part.type.body.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
  part.ink(ink),
);

/// What stands between the parts of a date. Not exported.
Widget weDateLiteral(
  BuildContext context,
  List<WeStyle?> layers,
  String literal, {
  bool enabled = true,
}) {
  final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
  return Text(
    literal,
    style: part.text(part.type.body, part.ink(part.colors.inkMuted)),
  );
}

/// One part of a date or a time: the day, the hour. [first] is the part that
/// begins the line. Not exported.
Widget weDateSegment(
  BuildContext context,
  List<WeStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
  RawDateSegmentType? first,
}) {
  final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  // An hour and a first part of one figure stand at the sign after them, not in
  // the middle of the room for two. Under a finger that room is wide: they stand
  // no further in it than a field's words do from its edge.
  final begins = segment.type == first;
  final one =
      (begins || segment.type == RawDateSegmentType.hour) &&
      segment.text.length == 1;
  final narrow = one && _isPointed(context), wide = one && !narrow;
  return RawTapTargetPadding(
    alignment: !narrow
        ? Alignment.center
        : begins
        ? AlignmentDirectional.centerEnd
        : Alignment.centerRight,
    child: WeWellSpot(
      active: here,
      child: ConstrainedBox(
        // One figure is as wide to hit as two.
        constraints: BoxConstraints(minWidth: narrow ? 0 : 24),
        child: Padding(
          padding: wide
              ? const EdgeInsetsDirectional.fromSTEB(6, 2, 3, 2)
              : EdgeInsets.symmetric(
                  // Four figures fill a finger's room: the stroke before them
                  // keeps its distance.
                  horizontal: segment.text.length > 3 && !_isPointed(context)
                      ? 8
                      : 3,
                  vertical: 2,
                ),
          child: Align(
            alignment: wide
                ? AlignmentDirectional.centerStart
                : Alignment.center,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              segment.text,
              style: _segmentText(
                part,
                segment.isPlaceholder ? c.inkFaint : c.ink,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
