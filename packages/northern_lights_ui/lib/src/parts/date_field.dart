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
typedef AuroraTimeOfDay = RawTimeOfDay;

/// A field a date is typed in, a day, a month and a year in the reader's own
/// order.
///
/// Digits fill it from part to part; the arrow keys change the part they are
/// on. Its button opens a calendar.
///
/// ```dart
/// AuroraDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraDateField extends StatelessWidget {
  /// A field for the day [value].
  const AuroraDateField({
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

  /// Its look over [AuroraThemeData.textFieldStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: AuroraChooser(
        title: labelText ?? semanticLabel ?? words.datePickerHelpText,
        builder: (context, close) => AuroraCalendar(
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
              frameBuilder: (context, states, segments) => auroraSegmentWell(
                context,
                layers,
                segments,
                icon: AuroraIcons.calendar,
                iconLabel: words.datePickerHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                first:
                    (Directionality.of(context) == TextDirection.rtl
                        ? words.dateFieldPattern.endsWith('y')
                        : words.dateFieldPattern.startsWith('y'))
                    ? '0000'
                    : '00',
              ),
              literalBuilder: (context, literal) =>
                  auroraDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  auroraDateSegment(context, layers, segment, enabled: enabled),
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field a time is typed in: the hours, the minutes and, with
/// [showSeconds], the seconds. Its button opens wheels to turn.
///
/// ```dart
/// AuroraTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraTimeField extends StatelessWidget {
  /// A field for the time [value].
  const AuroraTimeField({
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
  final AuroraTimeOfDay? value;

  /// Called with the time once it is whole, or null when a part is taken away;
  /// null turns the field off.
  final ValueChanged<AuroraTimeOfDay?>? onChanged;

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

  /// Its look over [AuroraThemeData.textFieldStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = onChanged != null;
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: AuroraChooser(
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        builder: (context, close) => AuroraTimeWheels(
          initialValue: value,
          showSeconds: showSeconds,
          alwaysUse24HourFormat: long,
          style: AuroraPart(context, layers, const {}).effects.asStyle(),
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
              frameBuilder: (context, states, segments) => auroraSegmentWell(
                context,
                layers,
                segments,
                icon: AuroraIcons.clock,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                first: auroraFirstOfTime(context, words, value, long: long),
              ),
              literalBuilder: (context, literal) =>
                  auroraDateLiteral(context, layers, literal, enabled: enabled),
              segmentBuilder: (context, segment) =>
                  auroraDateSegment(context, layers, segment, enabled: enabled),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AuroraTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// What the first part of a time field that shows [value] is as wide as. Not
/// exported.
String auroraFirstOfTime(
  BuildContext context,
  RawWidgetsLocalizations words,
  AuroraTimeOfDay? value, {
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
Widget auroraSegmentWell(
  BuildContext context,
  List<AuroraStyle?> layers,
  Widget segments, {
  AuroraIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
  String first = '00',
}) {
  final part = AuroraPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  // The first part's words stand where a field's do, whatever room to hit the
  // part has round it.
  final painter = TextPainter(
    text: TextSpan(
      // In the reader's digits, as the part is.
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
  final box = painter.width + 6;
  painter.dispose();
  final target = RawTapTargets.of(context).sizeOn().width;
  final room = first.length == 1 && !part.isTouch
      ? target - box
      : first.length == 4
      ? _besideTwo(context, part)
      : (math.max(target, box) - box) / 2;
  final double start = math.max(1, 11 - math.max(0, room));
  return AuroraWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    padding: part.isTouch
        ? EdgeInsetsDirectional.fromSTEB(start, 1, icon == null ? 12 : 1, 1)
        : EdgeInsetsDirectional.fromSTEB(start, 4, icon == null ? 12 : 6, 4),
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
          AuroraFieldButton(
            icon: AuroraIcon(icon),
            semanticLabel: iconLabel!,
            onPressed: enabled ? onOpen : null,
            style: part.effects.asStyle(),
          ),
        ],
      ],
    ),
  );
}

TextStyle _segmentText(AuroraPart part, Color ink) => part.text(
  part.theme.textTheme.body.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(ink),
);

/// What stands between the parts of a date. Not exported.
Widget auroraDateLiteral(
  BuildContext context,
  List<AuroraStyle?> layers,
  String literal, {
  bool enabled = true,
}) {
  final part = AuroraPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  return Text(
    literal,
    style: part.text(part.theme.textTheme.body, part.ink(part.colors.inkMuted)),
  );
}

/// One part of a date or a time: the day, the hour. Not exported.
Widget auroraDateSegment(
  BuildContext context,
  List<AuroraStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
}) {
  final part = AuroraPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  // An hour of one figure stands at the colon after it, not in the middle of
  // the room for two. Under a finger that room is wide, and it stays.
  final narrow =
      !part.isTouch &&
      segment.type == RawDateSegmentType.hour &&
      segment.text.length == 1;
  // The four figures of a year are as wide as a finger needs. They have the room
  // two figures have beside them all the same, so that the strokes of a date
  // stand in the middle between its parts.
  final beside = segment.type == RawDateSegmentType.year
      ? _besideTwo(context, part)
      : 0.0;
  return RawTapTargetPadding(
    alignment: narrow ? Alignment.centerRight : Alignment.center,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: beside),
      child: AuroraWellSpot(
        active: here,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: here ? c.chosenOver : null,
            borderRadius: BorderRadius.circular(6),
          ),
          child: ConstrainedBox(
            // One figure is as wide to hit as two.
            constraints: BoxConstraints(minWidth: narrow ? 0 : 24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
              child: Center(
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
      ),
    ),
  );
}

// The room either side of a part of two figures, in the width a finger or a
// pointer needs.
double _besideTwo(BuildContext context, AuroraPart part) {
  final painter = TextPainter(
    text: TextSpan(
      text: RawWidgetsLocalizations.of(context).formatDecimal(0) * 2,
      style: DefaultTextStyle.of(context).style
          .merge(_segmentText(part, part.colors.ink)),
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final two = math.max(24, painter.width + 6);
  painter.dispose();
  return math.max(0, (RawTapTargets.of(context).sizeOn().width - two) / 2);
}
