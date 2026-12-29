import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'calendar.dart';
import 'chooser.dart';
import 'common.dart';
import 'field.dart';
import 'time_wheels.dart';
import 'well.dart';

/// A time of day, an hour and a minute.
///
/// {@category Inputs}
typedef HyperTimeOfDay = RawTimeOfDay;

/// A field a date is typed in, a day, a month and a year in the reader's own
/// order.
///
/// Digits fill it from part to part; the arrow keys change the part they are
/// on. Its button opens a calendar.
///
/// ```dart
/// HyperDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperDateField extends StatelessWidget {
  /// A field for the day [value].
  const HyperDateField({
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

  /// Its name, over it.
  final String? labelText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.textFieldStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return hyperField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: HyperChooser(
        spreads: true,
        title: labelText ?? semanticLabel ?? words.datePickerHelpText,
        builder: (context, close) => HyperCalendar(
          firstDate: firstDate ?? DateTime(1900),
          lastDate: lastDate ?? DateTime(2100, 12, 31),
          selectedDate: value,
          autofocus: true,
          onDateChanged: (next) {
            close();
            onChanged?.call(next);
          },
        ),
        fieldBuilder: (context, {required isOpen, required open}) =>
            RawDateField(
              value: value,
              onChanged: onChanged,
              firstDate: firstDate,
              lastDate: lastDate,
              semanticLabel: semanticLabel ?? labelText,
              frameBuilder: (context, states, segments) => hyperSegmentWell(
                context,
                layers,
                segments,
                icon: HyperIcons.calendar,
                iconLabel: words.datePickerHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                // From right to left a date's figures still read from the left:
                // its last part is the first at the field's edge.
                first:
                    words.dateFieldPattern.startsWith('y') ==
                        (Directionality.of(context) == TextDirection.ltr)
                    ? '0000'
                    : '00',
              ),
              literalBuilder: (context, literal) =>
                  hyperDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  hyperDateSegment(context, layers, segment, enabled: enabled),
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
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field a time is typed in: the hours, the minutes and, with
/// [showSeconds], the seconds. Its button opens wheels to turn.
///
/// ```dart
/// HyperTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class HyperTimeField extends StatelessWidget {
  /// A field for the time [value].
  const HyperTimeField({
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
  final HyperTimeOfDay? value;

  /// Called with the time once it is whole, or null when a part is taken away;
  /// null turns the field off.
  final ValueChanged<HyperTimeOfDay?>? onChanged;

  /// Whether it has seconds.
  final bool showSeconds;

  /// Whether the hours go to 24; as the device has it when null.
  final bool? alwaysUse24HourFormat;

  /// Its name, over it.
  final String? labelText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Its name for a screen reader, where no [labelText] shows one.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.textFieldStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = onChanged != null;
    return hyperField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: HyperChooser(
        spreads: true,
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        builder: (context, close) => HyperTimeWheels(
          initialValue: value,
          showSeconds: showSeconds,
          alwaysUse24HourFormat: long,
          style: HyperPart(context, layers, const {}).feel.asStyle(),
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
              frameBuilder: (context, states, segments) => hyperSegmentWell(
                context,
                layers,
                segments,
                icon: HyperIcons.clock,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                first: hyperFirstOfTime(context, value, long: long),
              ),
              literalBuilder: (context, literal) =>
                  hyperDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  hyperDateSegment(context, layers, segment, enabled: enabled),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HyperTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// What the first part of a time field that shows [value] is as wide as. Not
/// exported.
String hyperFirstOfTime(
  BuildContext context,
  HyperTimeOfDay? value, {
  required bool long,
}) {
  final words = RawWidgetsLocalizations.of(context);
  final pattern = words.timeFieldPattern(alwaysUse24HourFormat: long);
  if (pattern.startsWith('a')) return words.anteMeridiemAbbreviation;
  // From right to left the figures still read from the left: the minutes are
  // the first at the field's edge.
  if (Directionality.of(context) == TextDirection.rtl) return '00';
  if (value == null || !RegExp('^[hHkK](?![hHkK])').hasMatch(pattern)) {
    return '00';
  }
  final hour = long ? value.hour : (value.hour + 11) % 12 + 1;
  return hour < 10 ? '0' : '00';
}

/// The box round the parts of a date or a time, the first of which is as wide
/// as [first]. Not exported.
Widget hyperSegmentWell(
  BuildContext context,
  List<HyperStyle?> layers,
  Widget segments, {
  HyperIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
  String first = '00',
}) {
  final part = HyperPart(context, layers, {if (!enabled) WidgetState.disabled});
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
  final targets = RawTapTargets.of(context);
  final isTouch = targets.inputOn() == RawInput.touch;
  final pad = _segmentPad(isTouch);
  final box = painter.width + 2 * pad;
  final line = painter.height;
  painter.dispose();
  final Size(width: target, height: reach) = targets.sizeOn();
  final room = first.length == 1 && !isTouch
      ? target - box
      : (math.max(target, box) - box) / 2;
  final double start = math.max(1, 16 - pad - math.max(0, room));
  // As tall as a field with a line of text, in large text too.
  final above = math.max(4.0, (line + 30 - math.max(reach, line + 4)) / 2);
  return HyperWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    padding: EdgeInsetsDirectional.fromSTEB(
      start,
      above,
      icon == null ? 16 : hyperKeySide(context),
      above,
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
          HyperFieldButton(
            icon: HyperIcon(icon),
            semanticLabel: iconLabel!,
            onPressed: enabled ? onOpen : null,
          ),
        ],
      ],
    ),
  );
}

// The room at both sides of a part of a date: under a finger the year has as
// much of it as the day.
double _segmentPad(bool isTouch) => isTouch ? 8 : 3;

TextStyle _segmentText(HyperPart part, Color ink) => part.text(
  part.theme.textTheme.body.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(ink),
);

/// What stands between the parts of a date. Not exported.
Widget hyperDateLiteral(
  BuildContext context,
  List<HyperStyle?> layers,
  String literal, {
  bool enabled = true,
}) {
  final part = HyperPart(context, layers, {if (!enabled) WidgetState.disabled});
  return Text(
    literal,
    style: part.text(part.theme.textTheme.body, part.ink(part.colors.inkMuted)),
  );
}

/// One part of a date or a time: the day, the hour. Not exported.
Widget hyperDateSegment(
  BuildContext context,
  List<HyperStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
}) {
  final part = HyperPart(context, layers, {if (!enabled) WidgetState.disabled});
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  // An hour of one figure stands at the colon after it, not in the middle of
  // the room for two. Under a finger that room is wide, and it stays.
  final isTouch = RawTapTargets.of(context).inputOn() == RawInput.touch;
  final narrow =
      !isTouch &&
      segment.type == RawDateSegmentType.hour &&
      segment.text.length == 1;
  return RawTapTargetPadding(
    // The colon is at its right from right to left too.
    alignment: narrow ? Alignment.centerRight : Alignment.center,
    child: HyperWellSpot(
      active: here,
      child: ConstrainedBox(
        // One figure is as wide to hit as two.
        constraints: BoxConstraints(minWidth: narrow ? 0 : 24),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: _segmentPad(isTouch),
            vertical: 2,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              segment.text,
              style: _segmentText(part, segment.isPlaceholder ? c.hint : c.ink),
            ),
          ),
        ),
      ),
    ),
  );
}
