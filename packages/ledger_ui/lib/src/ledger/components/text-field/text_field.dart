import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../editing.dart';
import '../../parts/cap_center.dart';
import '../../parts/field_frame.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../../parts/entry_open.dart';
import '../../parts/take_key.dart';

/// A text field for one line.
///
/// It takes part in a form with a [validator] or [onSaved], as Flutter's
/// `TextFormField` does. A form's `reset()` removes the error and leaves the
/// text of your [controller]: clear that yourself.
///
/// ```dart
/// LedgerTextField(labelText: 'Name', hintText: 'As it is on the account', controller: name)
/// ```
///
/// ```dart
/// LedgerTextField(labelText: 'Amount', prefix: r'$', hintText: '0.00', keyboardType: const TextInputType.numberWithOptions(decimal: true))
/// ```
///
/// ```dart
/// LedgerTextField(labelText: 'Email', errorText: 'Enter an email address', onChanged: (v) {})
/// ```
class LedgerTextField extends StatefulWidget {
  /// A field labelled [labelText].
  const LedgerTextField({
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.suggestion,
    this.helperText,
    this.errorText,
    this.prefix,
    this.trailing,
    this.isRequired = false,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
    this.style,
    super.key,
  }) : assert(maxLines == null || maxLines > 0),
       assert(minLines == null || minLines > 0);

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The whole text as it could go on; what is still missing is shown after the
  /// caret, in grey.
  ///
  /// Tab takes all of it, Alt or Ctrl with the arrow key one word, and Escape
  /// hides it. On a phone a small button takes it.
  final String? suggestion;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// The sign of a currency before the text. It makes the text larger, as for
  /// an amount.
  final String? prefix;

  /// A small button at the end, such as one to clear the text.
  final Widget? trailing;

  /// Whether something must be typed.
  final bool isRequired;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can only be read and copied.
  final bool readOnly;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// When the keyboard begins with a capital letter.
  final TextCapitalization textCapitalization;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// The number of lines it grows to; null for no limit.
  final int? maxLines;

  /// The least number of lines.
  final int? minLines;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the keyboard's action button is pressed. The
  /// field then loses the focus; to keep it, use [onEditingComplete] instead.
  final ValueChanged<String>? onSubmitted;

  /// Called when the keyboard's action button is pressed. The field keeps the
  /// focus then.
  final VoidCallback? onEditingComplete;

  /// Checks the text in a form and returns an error text, or null when it is
  /// right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] is called before the form is sent; null follows the form.
  final AutovalidateMode? autovalidateMode;

  /// Its style, over [LedgerComponentThemes.textField]. `sideColor` is the line
  /// below the text.
  ///
  /// Doesn't use `overlayColor` and `iconSize`.
  final LedgerStyle? style;

  /// The text style of what is typed.
  static TextStyle textStyleOf(LedgerThemeData t) => t.rowTitle
      .sized(16)
      .line(24)
      .copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// The text style of an amount, which is a field with a [prefix].
  static TextStyle sumOf(LedgerThemeData t) => t.figureSmall
      .sized(22)
      .line(24)
      .tracked(0)
      .copyWith(leadingDistribution: TextLeadingDistribution.even);

  /// The height of the field in [t].
  static double heightOf(LedgerThemeData t) =>
      t.density.height(_height, least: 24);

  static const double _height = 48;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('prefix', prefix, defaultValue: null))
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'isRequired'))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscureText'),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(IntProperty('minLines', minLines, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldValidator<String>>.has(
          'validator',
          validator,
        ),
      )
      ..add(ObjectFlagProperty<FormFieldSetter<String>>.has('onSaved', onSaved))
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  State<LedgerTextField> createState() => _LedgerTextFieldState();
}

class _LedgerTextFieldState extends State<LedgerTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  // The node the field listens to for its focus, to come into view whole.
  late FocusNode _listened;

  @override
  void initState() {
    super.initState();
    _listened = _focus..addListener(_focusChanged);
  }

  // A field that takes the focus comes into view whole, its label and its
  // problem with it, before Flutter's text field shows its caret and 20
  // round it (a Ledger field's label stands above those 20): a form's
  // first problem, focused after its check, is read with its name.
  void _focusChanged() {
    if (!_listened.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_listened.hasFocus) return;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      // With the room a form's column keeps under the bar round it.
      box.showOnScreen(
        rect: Rect.fromLTRB(
          0,
          -_revealRoom,
          box.size.width,
          box.size.height + _revealRoom,
        ),
      );
    });
  }

  @override
  void didUpdateWidget(LedgerTextField old) {
    super.didUpdateWidget(old);
    if (!identical(_focus, _listened)) {
      _listened.removeListener(_focusChanged);
      _listened = _focus..addListener(_focusChanged);
    }
    // Flutter's TextField's swap: the words carry over when the caller
    // takes its controller back, and the input's own goes when one comes.
    if (widget.controller == null && old.controller != null) {
      _ownController = TextEditingController.fromValue(old.controller!.value);
    } else if (widget.controller != null && old.controller == null) {
      _ownController?.dispose();
      _ownController = null;
    }
  }

  @override
  void dispose() {
    _listened.removeListener(_focusChanged);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget;
    if (field.validator == null && field.onSaved == null) {
      return _field(context, field.errorText, field.onChanged);
    }
    // In a form: ui_core's RawFormField round it, the form's error shown on
    // it, and its focus the one a failed submit asks for.
    return RawFormField<String>(
      focusNode: _focus,
      initialValue: _controller.text,
      validator: field.validator == null
          ? null
          : (_) => field.validator!(_controller.text),
      onSaved: field.onSaved == null
          ? null
          : (_) => field.onSaved!(_controller.text),
      autovalidateMode: field.autovalidateMode,
      enabled: field.enabled,
      builder: (state) =>
          _field(context, field.errorText ?? state.errorText, (value) {
            state.didChange(value);
            field.onChanged?.call(value);
          }),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    final t = context.ledgerTheme;
    final enabled = widget.enabled;
    final so = LedgerStyleOf(
      [widget.style, t.components.textField],
      {
        if (!enabled) WidgetState.disabled,
        if (errorText != null || RawInputDecorator.isErrorOf(context))
          WidgetState.error,
      },
    );
    final ink =
        so.foregroundColor ?? (enabled ? t.textPrimary : t.textTertiary);
    final words = so.textStyleIn(
      widget.prefix == null
          ? LedgerTextField.textStyleOf(t)
          : LedgerTextField.sumOf(t),
      ink,
    );
    final oneLine = widget.maxLines == 1 || widget.obscureText;
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      // What Material's field laid under the look's words, the words winning.
      style: _materialBody.merge(words),
      cursorColor: t.textPrimary,
      cursorWidth: 1.5,
      enabled: enabled,
      readOnly: widget.readOnly,
      obscureText: widget.obscureText,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      minLines: widget.minLines,
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      keyboardAppearance: t.brightness,
      contextMenuBuilder: LedgerTextContextMenu.editable,
      selectionControls: LedgerTextSelectionControls.of(
        RawPlatformScope.of(context),
      ),
      magnifierConfiguration: LedgerTextMagnifier.configuration,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: t.textTertiary),
      suggestionButtonBuilder: (context, take) => LedgerTakeKey(take: take),
      builder: (context, details) {
        final editable = details.editableText;
        final hint = widget.hintText;
        final box = RawTextEntryBox(
          minHeight: ledgerGrownHeight(context, LedgerTextField.heightOf(t)),
          controller: hint == null ? null : _controller,
          // Suggested words stand where the hint would.
          hint: hint == null || details.suggested != null
              ? null
              : Text(
                  hint,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  // A hint is words: the third ink (4.6:1), lighter in weight
                  // than the words typed; the faint ink is for rules only.
                  style: words
                      .copyWith(fontWeight: FontWeight.w400)
                      .colored(t.textTertiary),
                ),
          maxLines: widget.maxLines,
          child: editable,
        );
        // Its capitals on the middle of their line, as every face's label (the
        // typed words and the hint share their baseline, so either reads).
        final entry = ledgerCapCenter(words, box);
        final prefix = widget.prefix;
        final trailing = widget.trailing;
        final across = oneLine
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start;
        final hinted = hint == null
            ? entry
            : Semantics(hint: hint, child: entry);
        // A combobox's entry says whether its list stands open.
        final open = LedgerEntryOpen.maybeOf(context);
        final typed = open == null
            ? hinted
            : Semantics(expanded: open, child: hinted);
        final line = Row(
          // What stands at the end is on the last line, in its middle.
          crossAxisAlignment: oneLine
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.end,
          spacing: _gap,
          children: [
            Expanded(
              child: prefix == null
                  ? typed
                  // A sum reads left to right in either direction, its sign
                  // before the figures.
                  : Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        crossAxisAlignment: across,
                        spacing: _gap,
                        children: [
                          ExcludeSemantics(
                            child: ledgerCapCenter(
                              LedgerTextField.sumOf(t),
                              Text(
                                prefix,
                                style: LedgerTextField.sumOf(t)
                                    .colored(t.textSecondary),
                              ),
                            ),
                          ),
                          Expanded(child: typed),
                        ],
                      ),
                    ),
            ),
            if (trailing != null)
              oneLine
                  ? trailing
                  : ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: ledgerGrownHeight(
                          context,
                          LedgerTextField.heightOf(t),
                        ),
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: trailing,
                      ),
                    ),
          ],
        );
        final field = RawInputDecorator(
          labelText: widget.labelText,
          helperText: widget.helperText,
          errorText: errorText,
          required: widget.isRequired,
          enabled: enabled,
          focusNode: _focus,
          builder: (context, parts) => LedgerFieldFrame(
            parts: parts,
            line: parts.control,
            style: widget.style,
          ),
          // The whole written line is the field's: a tap on its sign or beside
          // its words focuses it as a tap on them does (its trailing act, a
          // press of its own, keeps its taps). The tap is for a pointer only,
          // as Flutter's text field's own gesture detector is: a screen reader
          // reaches the entry and the trailing act by their own nodes, and a
          // tap node round both would split the entry from the field's name.
          child: TextFieldTapRegion(
            child: MouseRegion(
              cursor: enabled ? SystemMouseCursors.text : MouseCursor.defer,
              child: line,
            ),
          ),
        );
        // Every field, a sum's too, takes its column: one width in a form.
        return field;
      },
    );
  }

  static const double _gap = 6;

  /// The space kept around a field that scrolls into view.
  static const double _revealRoom = 24;
}

// What Material's text field laid under a style it was given (its theme's
// body text): every value the given style sets wins over it.
const TextStyle _materialBody = TextStyle(
  inherit: false,
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: .5,
  height: 1.5,
  textBaseline: TextBaseline.alphabetic,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);
