import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'well.dart';

/// A time of day, an hour and a minute.
///
/// {@category Inputs}
typedef AuroraTimeOfDay = RawTimeOfDay;

/// A field a date is typed in, a day, a month and a year in the reader's own
/// order.
///
/// Digits fill it from part to part; the arrow keys change the part they are
/// on.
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
    final enabled = onChanged != null;
    return auroraField(
      layers: layers,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: RawDateField(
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
          enabled: enabled,
          wrong: errorText != null,
        ),
        literalBuilder: (context, literal) =>
            auroraDateLiteral(context, layers, literal, enabled: enabled),
        segmentBuilder: (context, segment) =>
            auroraDateSegment(context, layers, segment, enabled: enabled),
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
/// [showSeconds], the seconds.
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
    final enabled = onChanged != null;
    return auroraField(
      layers: layers,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      child: RawTimeField(
        value: value,
        onChanged: onChanged,
        showSeconds: showSeconds,
        alwaysUse24HourFormat: alwaysUse24HourFormat,
        semanticLabel: semanticLabel ?? labelText,
        frameBuilder: (context, states, segments) => auroraSegmentWell(
          context,
          layers,
          segments,
          icon: AuroraIcons.clock,
          enabled: enabled,
          wrong: errorText != null,
        ),
        literalBuilder: (context, literal) =>
            auroraDateLiteral(context, layers, literal, enabled: enabled),
        segmentBuilder: (context, segment) =>
            auroraDateSegment(context, layers, segment, enabled: enabled),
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

/// The box round the parts of a date or a time. Not exported.
Widget auroraSegmentWell(
  BuildContext context,
  List<AuroraStyle?> layers,
  Widget segments, {
  required AuroraIconData icon,
  bool enabled = true,
  bool wrong = false,
}) {
  final part = AuroraPart(context, layers, {
    if (!enabled) WidgetState.disabled,
  });
  return AuroraWell(
    layers: layers,
    enabled: enabled,
    isError: wrong,
    padding: const EdgeInsetsDirectional.fromSTEB(11, 4, 12, 4),
    child: Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: segments,
          ),
        ),
        const SizedBox(width: 8),
        AuroraIcon(icon, size: 18, color: part.iconInk(part.colors.inkMuted)),
      ],
    ),
  );
}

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
  return RawTapTargetPadding(
    child: AuroraWellSpot(
      active: here,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: here ? c.chosenOver : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: ConstrainedBox(
          // One figure is as wide to hit as two.
          constraints: const BoxConstraints(minWidth: 24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                segment.text,
                style: part.text(
                  part.theme.textTheme.body.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  part.ink(segment.isPlaceholder ? c.inkFaint : c.ink),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
