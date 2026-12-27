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
typedef BacklitTimeOfDay = RawTimeOfDay;

/// A field a date is typed in, a day, a month and a year in the reader's own
/// order.
///
/// Digits fill it from part to part; the arrow keys change the part they are
/// on. Its button opens a calendar.
///
/// ```dart
/// BacklitDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class BacklitDateField extends StatelessWidget {
  /// A field for the day [value].
  const BacklitDateField({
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

  /// Its look over [BacklitThemeData.textFieldStyle].
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return backlitField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: BacklitChooser(
        title: labelText ?? semanticLabel ?? words.datePickerHelpText,
        builder: (context, close) => BacklitCalendar(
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
              frameBuilder: (context, states, segments) => backlitSegmentWell(
                context,
                layers,
                segments,
                icon: BacklitIcons.calendar,
                iconLabel: words.datePickerHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                first: words.dateFieldPattern.startsWith('y') ? '0000' : '00',
              ),
              literalBuilder: (context, literal) => backlitDateLiteral(
                context,
                layers,
                literal,
                enabled: enabled,
              ),
              segmentBuilder: (context, segment) => backlitDateSegment(
                context,
                layers,
                segment,
                enabled: enabled,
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
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field a time is typed in: the hours, the minutes and, with
/// [showSeconds], the seconds. Its button opens wheels to turn.
///
/// ```dart
/// BacklitTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class BacklitTimeField extends StatelessWidget {
  /// A field for the time [value].
  const BacklitTimeField({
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
  final BacklitTimeOfDay? value;

  /// Called with the time once it is whole, or null when a part is taken away;
  /// null turns the field off.
  final ValueChanged<BacklitTimeOfDay?>? onChanged;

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

  /// Its look over [BacklitThemeData.textFieldStyle].
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = onChanged != null;
    return backlitField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: BacklitChooser(
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        builder: (context, close) => BacklitTimeWheels(
          initialValue: value,
          showSeconds: showSeconds,
          alwaysUse24HourFormat: long,
          style: BacklitPart(context, layers, const {}).effects.asStyle(),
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
              frameBuilder: (context, states, segments) => backlitSegmentWell(
                context,
                layers,
                segments,
                icon: BacklitIcons.clock,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                first: backlitFirstOfTime(words, value, long: long),
              ),
              literalBuilder: (context, literal) => backlitDateLiteral(
                context,
                layers,
                literal,
                enabled: enabled,
              ),
              segmentBuilder: (context, segment) => backlitDateSegment(
                context,
                layers,
                segment,
                enabled: enabled,
              ),
            ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<BacklitTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// What the first part of a time field that shows [value] is as wide as. Not
/// exported.
String backlitFirstOfTime(
  RawWidgetsLocalizations words,
  BacklitTimeOfDay? value, {
  required bool long,
}) {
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
Widget backlitSegmentWell(
  BuildContext context,
  List<BacklitStyle?> layers,
  Widget segments, {
  BacklitIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
  String first = '00',
}) {
  final part = BacklitPart(context, layers, {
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
  final line = painter.height;
  painter.dispose();
  final target = RawTapTargets.of(context).sizeOn().width;
  final room = first.length == 1 && !part.isTouch
      ? target - box
      : (math.max(target, box) - box) / 2;
  final double start = math.max(1, 13 - math.max(0, room));
  final above = part.isTouch ? 1.0 : 4.0;
  return BacklitWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    padding: part.isTouch
        ? EdgeInsetsDirectional.fromSTEB(
            start,
            above,
            icon == null ? 14 : 1,
            above,
          )
        : EdgeInsetsDirectional.fromSTEB(
            start,
            above,
            icon == null ? 14 : 6,
            above,
          ),
    child: ConstrainedBox(
      // As tall as a field with a line of text, in large text too.
      constraints: BoxConstraints(minHeight: line + 24 - 2 * above),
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
            BacklitFieldButton(
              icon: BacklitIcon(icon),
              semanticLabel: iconLabel!,
              onPressed: enabled ? onOpen : null,
              style: part.effects.asStyle(),
            ),
          ],
        ],
      ),
    ),
  );
}

TextStyle _segmentText(BacklitPart part, Color ink) => part.text(
  part.theme.textTheme.body.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  ),
  part.ink(ink),
);

/// What stands between the parts of a date. Not exported.
Widget backlitDateLiteral(
  BuildContext context,
  List<BacklitStyle?> layers,
  String literal, {
  bool enabled = true,
}) {
  final part = BacklitPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 1),
    child: Text(
      literal,
      style: part.text(
        part.theme.textTheme.body,
        part.ink(part.colors.inkMuted),
      ),
    ),
  );
}

/// One part of a date or a time: the day, the hour. Not exported.
Widget backlitDateSegment(
  BuildContext context,
  List<BacklitStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
}) {
  final part = BacklitPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  // An hour of one figure stands at the colon after it, not in the middle of
  // the room for two.
  final short =
      !part.isTouch &&
      segment.type == RawDateSegmentType.hour &&
      segment.text.length == 1;
  return RawTapTargetPadding(
    alignment: short
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.center,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: here ? c.raisedOver : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        child: Text(
          segment.text,
          style: _segmentText(part, segment.isPlaceholder ? c.inkFaint : c.ink),
        ),
      ),
    ),
  );
}
