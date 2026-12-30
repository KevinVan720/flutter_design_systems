import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../localizations.dart';
import '../../theme.dart';
import '../text-field/text_field.dart';

/// A text field for several lines, which grows with the text.
///
/// With [maxLength] a text below it says how many characters are left.
///
/// ```dart
/// CivicTextArea(
///   labelText: 'Why do you need a visitor permit?',
///   helperText: 'Do not include personal or financial information.',
///   maxLength: 500,
///   controller: reason,
/// )
/// ```
class CivicTextArea extends StatefulWidget {
  /// A field for several lines.
  const CivicTextArea({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.helperText,
    this.errorText,
    this.label,
    this.helper,
    this.error,
    this.hint,
    this.hintText,
    this.suggestion,
    this.maxLength,
    this.countMessage,
    this.minLines = 5,
    this.maxLines = 12,
    this.isPageHeading = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.onChanged,
    this.textCapitalization = TextCapitalization.sentences,
    this.inputFormatters,
    this.style,
  }) : assert(maxLength == null || maxLength > 0),
       assert(minLines > 0 && maxLines >= minLines);

  /// The controller of the text; null creates one.
  final TextEditingController? controller;

  /// {@macro civic.focusNode}
  final FocusNode? focusNode;

  /// The label.
  final String? labelText;

  /// The help text under the label.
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

  /// Shown while it is empty.
  final String? hintText;

  /// The whole text as it could go on, starting with what is already typed. The
  /// rest is shown in grey after the cursor; Tab accepts it, Escape hides it,
  /// and on a phone a small button accepts it.
  final String? suggestion;

  /// A widget to show while it is empty, instead of [hintText].
  final Widget? hint;

  /// The largest number of characters; null for no limit. More can still be
  /// typed, so check the length when the user saves.
  final int? maxLength;

  /// Writes how many characters are left of [maxLength], as a number below 0
  /// when there are too many; [CivicLocalizations.characterCount] when null.
  final String Function(int left, int maxLength)? countMessage;

  /// The number of lines while it is empty.
  final int minLines;

  /// The number of lines from which it scrolls.
  final int maxLines;

  /// Whether the label is the heading of the page, for a page with one
  /// question.
  final bool isPageHeading;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be read and copied.
  final bool readOnly;

  /// {@macro civic.autofocus}
  final bool autofocus;

  /// Called with the text while it changes.
  final ValueChanged<String>? onChanged;

  /// Which letters the keyboard writes as capitals.
  final TextCapitalization textCapitalization;

  /// Change or limit the text while it is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// The style of the field, over [CivicThemeData.textFieldStyle].
  ///
  /// Doesn't use `iconSize`.
  final CivicStyle? style;

  @override
  State<CivicTextArea> createState() => _CivicTextAreaState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('helper', helper, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('error', error, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(IntProperty('maxLength', maxLength, defaultValue: null))
      ..add(IntProperty('minLines', minLines, defaultValue: 5))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 12))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _CivicTextAreaState extends State<CivicTextArea> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  Timer? _pause;
  String _spoken = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(CivicTextArea old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_changed);
      _controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _pause?.cancel();
    _controller.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  int get _length => _controller.text.characters.length;

  void _changed() {
    if (widget.maxLength == null) return;
    setState(() {});
    // The count is said once typing rests, not at every key.
    _pause?.cancel();
    _pause = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) setState(() => _spoken = _message());
    });
  }

  String _message() {
    final max = widget.maxLength!;
    final left = _controller.text.isEmpty ? max : max - _length;
    return (widget.countMessage ??
        CivicLocalizations.of(context).characterCount)(left, max);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final max = widget.maxLength;
    final over = max != null && _length > max;
    final field = CivicTextField(
      controller: _controller,
      focusNode: widget.focusNode,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      hintText: widget.hintText,
      suggestion: widget.suggestion,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      hint: widget.hint,
      isPageHeading: widget.isPageHeading,
      isError: over,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      style: widget.style,
    );
    if (max == null) return field;
    final words = context.civicText.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        const SizedBox(height: CivicSpacing.s8),
        // Shown at once; said when typing rests ([_spoken]).
        ExcludeSemantics(
          child: Text(
            _message(),
            style: over
                ? words.copyWith(color: t.danger, fontWeight: FontWeight.w700)
                : words.copyWith(color: t.textSecondary),
          ),
        ),
        Semantics(liveRegion: true, label: _spoken, child: const SizedBox()),
      ],
    );
  }
}
