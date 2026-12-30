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

  /// The first day that can be chosen.
  final DateTime? firstDate;

  /// The last day that can be chosen.
  final DateTime? lastDate;

  /// Its name, before what is in it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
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

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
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

/// The box round the parts of a date or a time. Not exported.
Widget weSegmentWell(
  BuildContext context,
  List<WeStyle?> layers,
  Widget segments, {
  WeIconData? icon,
  String? iconLabel,
  VoidCallback? onOpen,
  bool enabled = true,
  bool wrong = false,
}) {
  final under = weNameIsOver(context);
  return WeWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    writes: true,
    whole: true,
    // The first part's words stand where a field's do.
    lead: _segmentPad,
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

// The room at both sides of a part's words.
const double _segmentPad = 3;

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

/// One part of a date or a time: the day, the hour. Not exported.
Widget weDateSegment(
  BuildContext context,
  List<WeStyle?> layers,
  RawDateSegmentDetails segment, {
  bool enabled = true,
}) {
  final part = WePart(context, layers, {if (!enabled) WidgetState.disabled});
  final c = part.colors;
  final here = segment.states.contains(WidgetState.focused);
  return RawTapTargetPadding(
    // No room beside a part: it would spread the figures. A press beside them all
    // goes to the first.
    minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
    child: WeWellSpot(
      active: here,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _segmentPad,
          vertical: 2,
        ),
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
  );
}
