import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawInputDecorator, RawWidgetsLocalizations;

import '../../theme.dart';
import '../fieldset/fieldset.dart';
import '../text-field/text_field.dart';

/// One of the fields of a [CivicDateInput].
enum CivicDatePart {
  /// The day.
  day,

  /// The month.
  month,

  /// The year.
  year,
}

/// Three fields to type a date that people know, such as a date of birth. Their
/// order is the one of the app's language.
///
/// For a date that people choose, use a [CivicDatePicker]. The input doesn't
/// check the date: read the fields, and set [errorText] and [errorParts].
///
/// ```dart
/// CivicDateInput(
///   labelText: 'What is your date of birth?',
///   helperText: 'For example, 27 3 1987',
///   dayLabel: 'Day',
///   monthLabel: 'Month',
///   yearLabel: 'Year',
///   dayController: day,
///   monthController: month,
///   yearController: year,
/// )
/// ```
class CivicDateInput extends StatelessWidget {
  /// Three fields for a date.
  const CivicDateInput({
    super.key,
    required this.dayLabel,
    required this.monthLabel,
    required this.yearLabel,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.errorParts = const {},
    this.isPageHeading = false,
    this.dayController,
    this.monthController,
    this.yearController,
    this.dayFocusNode,
    this.monthFocusNode,
    this.yearFocusNode,
    this.onChanged,
    this.enabled = true,
    this.style,
  });

  /// The label of the day, in the app's language.
  final String dayLabel;

  /// The label of the month.
  final String monthLabel;

  /// The label of the year.
  final String yearLabel;

  /// The label.
  final String? labelText;

  /// The help text under the label, such as an example.
  final String? helperText;

  /// The error text; null when there is no error.
  final String? errorText;

  /// A widget as the label, instead of [labelText].
  final Widget? label;

  /// A widget as the help text, instead of [helperText].
  final Widget? helper;

  /// A widget as the error text, instead of [errorText]. When it isn't a
  /// [Text], set [errorText] too, for a screen reader.
  final Widget? error;

  /// The fields that are wrong and get a red border; all of them when empty.
  /// Only with an error text.
  final Set<CivicDatePart> errorParts;

  /// Whether the label is the heading of the page, for a page with one
  /// question.
  final bool isPageHeading;

  /// The controller of the day; null creates one.
  final TextEditingController? dayController;

  /// The controller of the month; null creates one.
  final TextEditingController? monthController;

  /// The controller of the year; null creates one.
  final TextEditingController? yearController;

  /// The focus node of the day; null creates one.
  final FocusNode? dayFocusNode;

  /// The focus node of the month; null creates one.
  final FocusNode? monthFocusNode;

  /// The focus node of the year; null creates one.
  final FocusNode? yearFocusNode;

  /// Called with the field and its text while they change.
  final void Function(CivicDatePart part, String value)? onChanged;

  /// Whether it can be used.
  final bool enabled;

  /// The style of the fields, over [CivicThemeData.textFieldStyle].
  ///
  /// Doesn't use `iconSize`.
  final CivicStyle? style;

  /// The order of the fields in the language of [words]: month, day, year in
  /// American English; day, month, year in British English.
  static List<CivicDatePart> partsOf(RawWidgetsLocalizations words) {
    final pattern = words.dateFieldPattern;
    int at(String letters) {
      final i = pattern.indexOf(RegExp('[$letters]'));
      return i < 0 ? pattern.length : i;
    }

    final place = {
      CivicDatePart.day: at('d'),
      CivicDatePart.month: at('ML'),
      CivicDatePart.year: at('y'),
    };
    return [...CivicDatePart.values]
      ..sort((a, b) => place[a]!.compareTo(place[b]!));
  }

  @override
  Widget build(BuildContext context) {
    // Where no box is named, an error marks all three; a field's round it
    // marks all three too.
    final marked =
        errorText == null &&
            error == null &&
            !RawInputDecorator.isErrorOf(context)
        ? const <CivicDatePart>{}
        : errorParts.isEmpty
        ? CivicDatePart.values.toSet()
        : errorParts;
    final numbers = RawWidgetsLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final text = context.civicText;
    final words = text.body.copyWith(
      fontSize: scaler.scale(text.body.fontSize ?? 19),
    );
    // Each box as wide as its characters, or its label where that is wider.
    double widthOf(String label, int characters) {
      final painter = TextPainter(
        text: TextSpan(text: label, style: text.body),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = painter.width;
      painter.dispose();
      final box = CivicTextField.widthFor(characters, words);
      return (w > box ? w : box).ceilToDouble();
    }

    Widget box(
      CivicDatePart part,
      String label,
      int width,
      TextEditingController? controller,
      FocusNode? node,
      Iterable<String> autofill,
    ) => SizedBox(
      width: widthOf(label, width),
      child: CivicTextField(
        labelText: label,
        controller: controller,
        focusNode: node,
        isError: marked.contains(part),
        enabled: enabled,
        keyboardType: TextInputType.number,
        inputFormatters: [
          // A digit of the reader's own (٢٧) is written as 0 to 9, which is
          // what the page reads.
          TextInputFormatter.withFunction(
            (_, next) => next.copyWith(
              text: next.text
                  .split('')
                  .map((c) => '${numbers.parseDecimal(c)?.toInt() ?? c}')
                  .join(),
            ),
          ),
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(width),
        ],
        autofillHints: autofill,
        textInputAction: part == partsOf(numbers).last
            ? TextInputAction.done
            : TextInputAction.next,
        onChanged: onChanged == null ? null : (v) => onChanged!(part, v),
        style: style,
      ),
    );
    return CivicFieldset(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: label,
      helper: helper,
      error: error,
      isPageHeading: isPageHeading,
      direction: Axis.horizontal,
      children: [
        for (final part in partsOf(numbers))
          switch (part) {
            CivicDatePart.day => box(
              part,
              dayLabel,
              2,
              dayController,
              dayFocusNode,
              const [AutofillHints.birthdayDay],
            ),
            CivicDatePart.month => box(
              part,
              monthLabel,
              2,
              monthController,
              monthFocusNode,
              const [AutofillHints.birthdayMonth],
            ),
            CivicDatePart.year => box(
              part,
              yearLabel,
              4,
              yearController,
              yearFocusNode,
              const [AutofillHints.birthdayYear],
            ),
          },
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(IterableProperty<CivicDatePart>('errorParts', errorParts))
      ..add(
        FlagProperty(
          'isPageHeading',
          value: isPageHeading,
          ifTrue: 'page heading',
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
