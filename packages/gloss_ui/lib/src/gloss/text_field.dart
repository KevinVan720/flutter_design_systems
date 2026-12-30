/// The text field.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/entry_parts.dart';
import 'parts/field_frame.dart';
import 'parts/field_text.dart';
import 'parts/glaze_state.dart';
import 'parts/in_field.dart';
import 'parts/part_style.dart';
import 'parts/take_key.dart';
import 'text_selection.dart';
import 'theme.dart';
import 'button.dart';

/// A field's label, 8 px above it.
///
/// ```dart
/// const GlossFieldLabel('Servings')
/// ```
class GlossFieldLabel extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.fieldLabelStyle].
  final GlossStyle? style;

  /// The label [text].
  const GlossFieldLabel(
    this.text, {
    this.style,
    super.key,
    this.enabled = true,
  });

  /// The text.
  final String text;

  /// Whether it can be used.
  final bool enabled;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).fieldLabelStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: GlossSpacing.small),
      child: Text(text, style: glossFieldLabelStyle(theme, enabled: enabled)),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// The text under a field: [errorText] in red, or else [helperText]. A screen
/// reader reads an error when it appears.
///
/// ```dart
/// const GlossFieldMessage(helperText: 'As it shows on the recipe')
/// ```
class GlossFieldMessage extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.fieldMessageStyle].
  final GlossStyle? style;

  /// The [helperText] or [errorText] under a field.
  const GlossFieldMessage({
    this.style,
    super.key,
    this.helperText,
    this.errorText,
    this.helper,
    this.error,
  });

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).fieldMessageStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final style = theme.textTheme.secondary;
    if (error != null || errorText != null) {
      return Padding(
        padding: const EdgeInsets.only(top: GlossSpacing.small),
        child: Semantics(
          liveRegion: true,
          child: glossContent(
            error ?? Text(errorText!),
            style: style.copyWith(color: c.danger),
          ),
        ),
      );
    }
    if (helper != null || helperText != null) {
      return Padding(
        padding: const EdgeInsets.only(top: GlossSpacing.small),
        child: glossContent(helper ?? Text(helperText!), style: style),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null));
  }
}

/// A text field with a label above and a help or error text below.
///
/// ```dart
/// GlossTextField(labelText: 'Name', hintText: 'Your name', onChanged: (value) {})
/// ```
class GlossTextField extends StatefulWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A field with [labelText] above it.
  const GlossTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.labelText,
    this.hint,
    this.hintText,
    this.suggestion,
    this.helper,
    this.helperText,
    this.error,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.semanticLabel,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// Custom label content.
  final Widget? label;

  /// An example or a format, shown while the field is empty. Don't use it as
  /// the label.
  final String? hintText;

  /// How the text could go on: the whole text, from its first letter. What it
  /// adds stands faintly after the caret while that is at the end. Tab takes
  /// all of it, Alt (Ctrl on Windows) with the arrow key one word, and Escape
  /// hides it; a phone shows a button.
  final String? suggestion;

  /// Custom hint content.
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Custom helper content.
  final Widget? helper;

  /// The error text under it.
  final String? errorText;

  /// Custom error content.
  final Widget? error;

  /// An icon at the start.
  final Widget? prefixIcon;

  /// Something at the end: a unit or a button.
  final Widget? suffix;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// How text is capitalised while typing.
  final TextCapitalization textCapitalization;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The most lines it grows to; null for no limit.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// The name for a screen reader; null uses [labelText].
  final String? semanticLabel;

  /// Its style, over [GlossThemeData.textFieldStyle].
  ///
  /// Doesn't use `alignment`, `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  State<GlossTextField> createState() => _GlossTextFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _GlossTextFieldState extends State<GlossTextField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
  }

  @override
  void didUpdateWidget(GlossTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocus)?.removeListener(_changed);
      if (widget.focusNode != null) {
        _ownFocus?.dispose();
        _ownFocus = null;
      }
      _focus.addListener(_changed);
    }
    if (old.controller != widget.controller && widget.controller != null) {
      _ownController?.dispose();
      _ownController = null;
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_changed);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final focused = _focus.hasFocus;
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (focused) WidgetState.focused,
      if (widget.error != null ||
          widget.errorText != null ||
          RawInputDecorator.isErrorOf(context))
        WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(
          color:
              layered.foregroundColor ??
              (widget.enabled ? c.text : c.textDisabled),
        );
    final oneLine = widget.maxLines == 1;
    // The lines an empty field shows: a hint of more would run out of its box.
    final shown = widget.minLines ?? widget.maxLines ?? 1;
    // The well every Gloss field is typed in: lit jade from inside when
    // focused, the ruby gel under its glaze while its error shows (as the
    // search, password and other fields take it).
    final face =
        glossEntryDecoration(
          theme,
          states,
          fill: layered.backgroundColor,
          edge: layered.sideColor,
          radius: glossCorner(theme, RawCorner.small),
        ).copyWith(
          // An app's corners for the well, else its own small step.
          shape: glossMould(layered, theme),
          side: layered.side,
          depth: layered.depth,
          shadows: layered.shadows,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.small,
            Directionality.of(context),
          ),
        );
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      style: glossFieldBaseStyle(theme).merge(words),
      cursorColor: c.jadeText,
      cursorWidth: 2,
      cursorRadius: const Radius.circular(1),
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      selectionColor: c.jadeTop.withValues(alpha: 0.32),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: GlossTextSelectionMenu.editable,
      selectionControls: GlossTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: GlossTextMagnifier.configuration,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.textSecondary),
      suggestionButtonBuilder: (context, take) => GlossTakeKey(take: take),
      builder: (context, details) {
        final height = glossConstraints(
          layered,
          minimum: Size(0, glossGrownHeight(context, theme.controlHeight)),
        ).minHeight;
        // In a field of several lines, what stands at its start is on the first
        // line and what stands at its end on the last: each is as high as a field
        // of one line.
        Widget beside(Widget child) => GlossInField(
          most: height - 8,
          child: oneLine
              ? child
              : ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: Center(widthFactor: 1, heightFactor: 1, child: child),
                ),
        );
        final entry = RawTextEntryBox(
          minHeight: height,
          controller: _controller,
          maxLines: widget.maxLines,
          // Suggested words stand where the hint would.
          hint: details.suggested != null
              ? null
              : widget.hint != null
              ? glossContent(
                  widget.hint!,
                  maxLines: shown,
                  overflow: TextOverflow.ellipsis,
                  style: words.copyWith(color: c.textSecondary),
                )
              : widget.hintText == null
              ? null
              : Text(
                  widget.hintText!,
                  maxLines: shown,
                  overflow: TextOverflow.ellipsis,
                  style: words.copyWith(color: c.textSecondary),
                ),
          child: Semantics(
            label: widget.semanticLabel ?? widget.labelText,
            hint: widget.hintText,
            child: details.editableText,
          ),
        );
        final box = MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          child: GlossGlazePointerSurface(
            enabled: widget.enabled,
            decoration: face,
            child: Row(
              crossAxisAlignment: oneLine
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: oneLine
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      if (widget.prefixIcon != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: GlossSpacing.medium,
                          ),
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 20,
                              color:
                                  layered.iconColor ??
                                  (widget.enabled
                                      ? c.textSecondary
                                      : c.textDisabled),
                            ),
                            child: beside(widget.prefixIcon!),
                          ),
                        ),
                      Expanded(
                        child: Padding(
                          // After a glyph the words start as close as in the
                          // search field's well.
                          padding:
                              layered.padding(Directionality.of(context)) ??
                              EdgeInsetsDirectional.only(
                                start: widget.prefixIcon == null
                                    ? GlossSpacing.regular
                                    : GlossSpacing.small,
                                end: GlossSpacing.regular,
                              ),
                          child: RawCapCenter(
                            capHeightFactor: glossCapHeightFactor,
                            child: entry,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.suffix != null)
                  Padding(
                    // The same space after a button with a surface as above it.
                    padding: EdgeInsetsDirectional.only(
                      end: glossHasFace(widget.suffix)
                          ? widget.suffix is GlossButton
                                ? 4
                                : math.max(
                                    0,
                                    (height - theme.controlHeight + 8) / 2,
                                  )
                          : GlossSpacing.medium,
                    ),
                    child: DefaultTextStyle(
                      style: glossAffixStyle(theme, enabled: widget.enabled),
                      // Its words stand on the value's line, as the value's
                      // capitals stand mid-well.
                      child: beside(
                        RawCapCenter(
                          capHeightFactor: glossCapHeightFactor,
                          child: widget.suffix!,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
        return GlossFieldFrame(
          label: widget.label,
          helper: widget.helper,
          error: widget.error,
          labelText: widget.labelText,
          helperText: widget.helperText,
          errorText: widget.errorText,
          enabled: widget.enabled,
          child: ConstrainedBox(
            constraints: glossConstraints(layered),
            child: box,
          ),
        );
      },
    );
  }
}

/// A [GlossTextField] in a [Form], as `TextFormField` is in Material:
/// [validator] returns the error text and [onSaved] receives the value.
///
/// Give either a [controller] or an [initialValue]. Resetting the form brings
/// back the initial value, also in the controller; to empty the fields, clear
/// the controllers after `reset()`.
///
/// ```dart
/// GlossTextFormField(labelText: 'Title', validator: (v) => (v ?? '').trim().isEmpty ? 'Enter the title' : null, onSaved: (v) => title = v!)
/// ```
class GlossTextFormField extends FormField<String> {
  /// A text field that belongs to its [Form].
  GlossTextFormField({
    this.controller,
    String? initialValue,
    FocusNode? focusNode,
    Widget? label,
    Widget? hint,
    Widget? helper,
    Widget? error,
    String? labelText,
    String? hintText,
    String? helperText,
    Widget? prefixIcon,
    Widget? suffix,
    bool obscureText = false,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Iterable<String>? autofillHints,
    List<TextInputFormatter>? inputFormatters,
    bool readOnly = false,
    bool autofocus = false,
    int? maxLines = 1,
    int? minLines,
    this.onChanged,
    ValueChanged<String>? onFieldSubmitted,
    GlossStyle? style,
    super.onSaved,
    super.validator,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.key,
  }) : assert(
         initialValue == null || controller == null,
         'Start the words in the controller or at initialValue, not both.',
       ),
       super(
         initialValue: controller?.text ?? initialValue ?? '',
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (field) {
           final state = field as _GlossTextFormFieldState;
           return GlossTextField(
             controller: state._controller,
             focusNode: focusNode,
             label: label,
             hint: hint,
             helper: helper,
             error: error,
             labelText: labelText,
             hintText: hintText,
             helperText: helperText,
             errorText: field.errorText,
             prefixIcon: prefixIcon,
             suffix: suffix,
             obscureText: obscureText,
             keyboardType: keyboardType,
             textInputAction: textInputAction,
             textCapitalization: textCapitalization,
             autofillHints: autofillHints,
             inputFormatters: inputFormatters,
             enabled: field.widget.enabled,
             readOnly: readOnly,
             autofocus: autofocus,
             maxLines: maxLines,
             minLines: minLines,
             style: GlossStyle.layered([
               style,
               GlossTheme.of(field.context).textFormFieldStyle,
             ]),
             onChanged: (text) {
               field.didChange(text);
               onChanged?.call(text);
             },
             onSubmitted: onFieldSubmitted,
           );
         },
       );

  /// The text; null creates a controller that starts with [initialValue].
  final TextEditingController? controller;

  /// Called when the text changes, also when the form resets.
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _GlossTextFormFieldState();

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
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      );
  }
}

class _GlossTextFormFieldState extends FormFieldState<String> {
  TextEditingController? _own;

  GlossTextFormField get _field => widget as GlossTextFormField;

  TextEditingController get _controller => _field.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (_field.controller == null) {
      _own = TextEditingController(text: widget.initialValue);
    }
    _controller.addListener(_fromController);
  }

  @override
  void didUpdateWidget(covariant GlossTextFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_field.controller == oldWidget.controller) return;
    (oldWidget.controller ?? _own)?.removeListener(_fromController);
    if (_field.controller == null) {
      _own = TextEditingController.fromValue(oldWidget.controller?.value);
    } else {
      _own?.dispose();
      _own = null;
      setValue(_field.controller!.text);
    }
    _controller.addListener(_fromController);
  }

  @override
  void dispose() {
    _controller.removeListener(_fromController);
    _own?.dispose();
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_controller.text != value) _controller.text = value ?? '';
  }

  @override
  void reset() {
    // The words go back first, so the controller's listener finds nothing
    // changed.
    _controller.text = widget.initialValue ?? '';
    super.reset();
    _field.onChanged?.call(_controller.text);
  }

  // Words set on the controller by the page count as the field's value.
  void _fromController() {
    if (_controller.text != value) didChange(_controller.text);
  }
}
