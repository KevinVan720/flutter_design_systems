import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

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
typedef NothingTimeOfDay = RawTimeOfDay;

/// A field a date is typed in, a day, a month and a year in the reader's own
/// order.
///
/// Digits fill it from part to part; the arrow keys change the part they are
/// on. Its button opens a calendar.
///
/// ```dart
/// NothingDateField(
///   labelText: 'Born',
///   value: born,
///   onChanged: (next) => setState(() => born = next),
/// )
/// ```
///
/// {@category Inputs}
class NothingDateField extends StatelessWidget {
  /// A field for the day [value].
  const NothingDateField({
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

  /// Its look over [NothingThemeData.textFieldStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final enabled = onChanged != null;
    return nothingField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: nothingDayChooser(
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
              frameBuilder: (context, states, segments) => nothingSegmentWell(
                context,
                layers,
                segments,
                icon: NothingIcons.calendar,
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
              literalBuilder: (context, literal) => nothingDateLiteral(
                context,
                layers,
                literal,
                enabled: enabled,
              ),
              segmentBuilder: (context, segment) => nothingDateSegment(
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// A field a time is typed in: the hours, the minutes and, with
/// [showSeconds], the seconds. Its button opens wheels to turn.
///
/// ```dart
/// NothingTimeField(
///   labelText: 'Starts at',
///   value: start,
///   onChanged: (next) => setState(() => start = next),
/// )
/// ```
///
/// {@category Inputs}
class NothingTimeField extends StatelessWidget {
  /// A field for the time [value].
  const NothingTimeField({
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
  final NothingTimeOfDay? value;

  /// Called with the time once it is whole, or null when a part is taken away;
  /// null turns the field off.
  final ValueChanged<NothingTimeOfDay?>? onChanged;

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

  /// Its look over [NothingThemeData.textFieldStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).textFieldStyle];
    final words = RawWidgetsLocalizations.of(context);
    final long =
        alwaysUse24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final enabled = onChanged != null;
    return nothingField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: NothingChooser(
        title: labelText ?? semanticLabel ?? words.timePickerDialHelpText,
        builder: (context, close) => NothingTimeWheels(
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
              frameBuilder: (context, states, segments) => nothingSegmentWell(
                context,
                layers,
                segments,
                icon: NothingIcons.clock,
                iconLabel: words.timePickerDialHelpText,
                onOpen: open,
                enabled: enabled,
                wrong: errorText != null,
                first: nothingFirstOfTime(context, words, value, long: long),
              ),
              literalBuilder: (context, literal) => nothingDateLiteral(
                context,
                layers,
                literal,
                enabled: enabled,
              ),
              segmentBuilder: (context, segment) => nothingDateSegment(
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
      ..add(DiagnosticsProperty<NothingTimeOfDay>('value', value))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// What the first part of a time field that shows [value] is as wide as. Not
/// exported.
String nothingFirstOfTime(
  BuildContext context,
  RawWidgetsLocalizations words,
  NothingTimeOfDay? value, {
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
Widget nothingSegmentWell(
  BuildContext context,
  List<NothingStyle?> layers,
  Widget segments, {
  NothingIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
  String first = '00',
}) {
  final part = NothingPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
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
  final box = painter.width + 6;
  painter.dispose();
  final target = RawTapTargets.of(context).sizeOn().width;
  final room = first.length == 1 && _isPointed(context)
      ? target - box
      : (math.max(target, box) - box) / 2;
  // A part has 3 round its words.
  final double start = math.max(
    0,
    (part.isCompact ? 14 : 16) - 3 - math.max(0, room),
  );
  return NothingWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    padding: !part.isCompact
        ? EdgeInsetsDirectional.fromSTEB(start, 1, icon == null ? 16 : 4, 1)
        : EdgeInsetsDirectional.fromSTEB(start, 4, icon == null ? 16 : 6, 4),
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
          NothingFieldButton(
            icon: NothingIcon(icon),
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

TextStyle _segmentText(NothingPart part, Color ink) => part.text(
  part.type.body.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
  part.ink(ink),
);

/// What stands between the parts of a date. Not exported.
Widget nothingDateLiteral(
  BuildContext context,
  List<NothingStyle?> layers,
  String literal, {
  bool enabled = true,
}) {
  final part = NothingPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  return Text(
    literal,
    style: part.text(part.type.body, part.ink(part.colors.inkMuted)),
  );
}

/// One part of a date or a time: the day, the hour. Not exported.
Widget nothingDateSegment(
  BuildContext context,
  List<NothingStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
}) {
  final part = NothingPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  // An hour of one figure stands at the colon after it, not in the middle of
  // the room for two. Under a finger that room is wide, and it stays.
  final narrow =
      _isPointed(context) &&
      segment.type == RawDateSegmentType.hour &&
      segment.text.length == 1;
  return RawTapTargetPadding(
    alignment: narrow ? Alignment.centerRight : Alignment.center,
    child: NothingWellSpot(
      active: here,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: here ? c.disc : null,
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
                  segment.isPlaceholder ? c.inkMuted : c.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
