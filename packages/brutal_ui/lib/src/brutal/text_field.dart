/// The text field: [BrutalTextField], with its [BrutalFieldLabel] and its
/// [BrutalFieldMessage].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/field_frame.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'shared/take_key.dart';
import 'surface.dart';
import 'theme.dart';
import 'button.dart';
import 'shared/slot.dart';
import 'shared/field_text.dart';
import 'text_selection.dart';

/// The label above a field.
///
/// ```dart
/// const BrutalFieldLabel(Text('Email'))
/// ```
class BrutalFieldLabel extends StatelessWidget {
  /// A label with this text.
  const BrutalFieldLabel(
    this.label, {
    super.key,
    this.enabled = true,
    this.style,
  });

  /// The text: a [Text] or any widget.
  final Widget label;

  /// Whether the field is enabled; the label of a disabled one is grey.
  final bool enabled;

  /// Its style, over [BrutalThemeData.fieldLabelStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layered = RawStyleOf(
      [style, theme.fieldLabelStyle],
      {if (!enabled) WidgetState.disabled},
    );
    return Padding(
      padding:
          layered.padding(Directionality.of(context)) ??
          const EdgeInsets.only(bottom: BrutalSpacing.small),
      child: brutalSlot(
        label,
        layered.text(
          theme.textTheme.label.copyWith(
            fontSize: 14,
            height: 20 / 14,
            color:
                layered.foregroundColor ??
                (enabled ? theme.colors.foreground : theme.colors.disabled),
          ),
        ),
        (w, s) => Text(w, style: s),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The text below a field: its help, or its error in the danger colour with a
/// small square before it. A screen reader reads an error when it appears.
///
/// ```dart
/// const BrutalFieldMessage(errorText: 'Enter the card number')
/// ```
class BrutalFieldMessage extends StatelessWidget {
  /// A help text or an error. With both, it shows the error.
  const BrutalFieldMessage({
    super.key,
    this.helperText,
    this.errorText,
    this.helper,
    this.error,
    this.failureLine,
    this.style,
  });

  /// The help text.
  final String? helperText;

  /// The error.
  final String? errorText;

  /// The help text as a widget, instead of [helperText].
  final Widget? helper;

  /// The error as a widget, instead of [errorText].
  final Widget? error;

  /// Wraps the error in your own widget. The error is then no live region, for
  /// a form package that has a screen reader read it itself.
  final Widget Function(Widget line)? failureLine;

  /// Its style, over [BrutalThemeData.fieldMessageStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`. An error has the
  /// error state.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final wrong = errorText != null || error != null;
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [this.style, theme.fieldMessageStyle],
      {if (wrong) WidgetState.error},
    );
    final style = layered.text(theme.textTheme.secondary);
    final padding =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.only(top: BrutalSpacing.small);
    if (wrong) {
      // An empty error marks the box alone; its words stand elsewhere.
      if (error == null && errorText!.isEmpty) return const SizedBox.shrink();
      final danger = layered.foregroundColor ?? c.danger;
      final line = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // The mark centred on the first line.
            padding: EdgeInsets.only(
              top:
                  ((style.fontSize ?? 14) * (style.height ?? 1) -
                      BrutalSpacing.small) /
                  2,
            ),
            child: SizedBox.square(
              dimension: BrutalSpacing.small,
              child: ColoredBox(color: danger),
            ),
          ),
          const SizedBox(width: BrutalSpacing.small),
          Expanded(
            child: brutalSlot(
              error ?? Text(errorText!),
              style.copyWith(color: danger),
              (w, s) => Text(w, style: s),
            ),
          ),
        ],
      );
      return Padding(
        padding: padding,
        child:
            failureLine?.call(line) ?? Semantics(liveRegion: true, child: line),
      );
    }
    if (helperText != null || helper != null) {
      return Padding(
        padding: padding,
        child: brutalSlot(
          helper ?? Text(helperText!),
          style.copyWith(color: layered.foregroundColor),
          (w, s) => Text(w, style: s),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        ObjectFlagProperty<Widget Function(Widget line)>.has(
          'failureLine',
          failureLine,
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A text field with a [labelText] above it and a [helperText] or an
/// [errorText] below it. It has one line, or more with [maxLines].
///
/// With a [validator] or [onSaved] it is part of a `RawForm` or of Flutter's
/// `Form`. The form's `reset()` hides the error, but doesn't change the text.
/// To empty the form, call `reset()` and then clear the controllers. A field
/// without a [controller] can't be cleared.
///
/// ```dart
/// BrutalTextField(labelText: 'Email', hintText: 'you@example.com', keyboardType: TextInputType.emailAddress, onChanged: (value) => email = value)
/// ```
class BrutalTextField extends StatefulWidget {
  /// A text field.
  const BrutalTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.suggestion,
    this.helperText,
    this.errorText,
    this.label,
    this.hint,
    this.helper,
    this.error,
    this.prefixIcon,
    this.suffix,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textDirection,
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
    this.onEditingComplete,
    this.decorate,
    this.failureLine,
    this.style,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  });

  /// The text; null uses a controller of its own.
  final TextEditingController? controller;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// The label above it.
  final String? labelText;

  /// A text in the empty field, such as an example. It is no substitute for a
  /// label.
  final String? hintText;

  /// How the text could go on: the whole text, from its first letter.
  ///
  /// While the cursor is at the end, the rest is shown after it in grey. Tab
  /// takes all of it, Alt (Ctrl on Windows) with the arrow key one word, and
  /// Escape hides it. On a phone a small button beside the field takes it.
  final String? suggestion;

  /// The help text below it.
  final String? helperText;

  /// The error below it, which also makes the border red; null for none. An
  /// empty string makes only the border red, for an error that is shown
  /// elsewhere.
  final String? errorText;

  /// The label as a widget, instead of [labelText].
  final Widget? label;

  /// The hint as a widget, instead of [hintText].
  final Widget? hint;

  /// The help text as a widget, instead of [helperText].
  final Widget? helper;

  /// The error as a widget, instead of [errorText].
  final Widget? error;

  /// An icon at the start of the field.
  final Widget? prefixIcon;

  /// A widget at the end of the field, such as a unit or a button.
  final Widget? suffix;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The action button of the on-screen keyboard.
  final TextInputAction? textInputAction;

  /// The direction of the text and the hint; null uses the app's. A card
  /// number, a code or a phone number is written from left to right in every
  /// language.
  final TextDirection? textDirection;

  /// Which letters the on-screen keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  /// The formatters for every change.
  final List<TextInputFormatter>? inputFormatters;

  /// Called with the new text after every change.
  final ValueChanged<String>? onChanged;

  /// Called when the action button of the keyboard is pressed; the field then
  /// loses the focus. To keep the focus, use [onEditingComplete] instead, never
  /// both.
  final ValueChanged<String>? onSubmitted;

  /// Whether it can be used; a disabled field is grey.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The greatest number of lines; null for no limit.
  final int? maxLines;

  /// The smallest number of lines.
  final int? minLines;

  /// Its label for a screen reader, when [labelText] isn't enough.
  final String? semanticLabel;

  /// Wraps the field's input in your own semantics, for a form package that
  /// names its fields itself. The field then has no label for a screen reader,
  /// so your widget has to give one.
  final Widget Function(Widget input)? decorate;

  /// Wraps the error in your own widget. The error is then no live region, for
  /// a form package that has a screen reader read it itself.
  final Widget Function(Widget line)? failureLine;

  /// Called when the action button of the keyboard is pressed, and the field
  /// keeps the focus: move it to the next field, or add what was typed.
  ///
  /// Don't use [onSubmitted] too. With both, typing no longer works in a
  /// browser when the field keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Its style, over [BrutalThemeData.textFieldStyle].
  ///
  /// Uses `backgroundColor`, `sideColor`, `foregroundColor`, `padding`, the
  /// sizes, `textStyle` and `iconSize`, in the states focused, error and
  /// disabled. The label uses [BrutalThemeData.fieldLabelStyle] and the message
  /// [BrutalThemeData.fieldMessageStyle].
  final BrutalStyle? style;

  /// Checks the text in a form: it returns the error to show, or null. When the
  /// form can't be submitted, the first field with an error gets the focus.
  ///
  /// Without a [validator] and [onSaved] the field isn't part of a form, and
  /// you set [errorText] yourself.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] checks the text; null does as the form: after the
  /// first submit that failed, at every change.
  final AutovalidateMode? autovalidateMode;

  @override
  State<BrutalTextField> createState() => _BrutalTextFieldState();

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
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

class _BrutalTextFieldState extends State<BrutalTextField> {
  // Whether a pointer rests on the box.
  bool _pointed = false;
  // An error given as a widget marks the box as its words would.
  String? get _errorWords =>
      widget.error == null ? null : brutalTextOf(widget.error) ?? '';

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
  void didUpdateWidget(BrutalTextField old) {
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
    final field = widget;
    if (field.validator == null && field.onSaved == null) {
      return _field(context, field.errorText ?? _errorWords, field.onChanged);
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
      builder: (state) => _field(
        context,
        field.errorText ?? state.errorText ?? _errorWords,
        (value) {
          state.didChange(value);
          field.onChanged?.call(value);
        },
      ),
    );
  }

  Widget _field(
    BuildContext context,
    String? errorText,
    ValueChanged<String>? onChanged,
  ) {
    // Its own error, or that of a field round it.
    final wrong = errorText != null || RawInputDecorator.isErrorOf(context);
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final states = <WidgetState>{
      if (!widget.enabled) WidgetState.disabled,
      if (_focus.hasFocus) WidgetState.focused,
      if (wrong) WidgetState.error,
    };
    final layered = RawStyleOf([widget.style, theme.textFieldStyle], states);
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(
          color:
              layered.foregroundColor ??
              (widget.enabled ? c.foreground : c.disabled),
        );
    final oneLine = widget.maxLines == 1;
    final face = layered.form(
      BrutalSurfaceDecoration(
        fill: layered.backgroundColor ?? c.surface,
        border:
            layered.ruleColor(c) ??
            (!widget.enabled
                ? c.disabled
                : wrong
                ? c.danger
                : c.foreground),
        foreground: words.color!,
        focus: _focus.hasFocus
            ? (wrong
                  ? c.danger
                  : theme.focusColorOn(layered.backgroundColor ?? c.surface))
            : c.foreground.withValues(alpha: 0),
      ),
    );
    final rule = theme.borderWidth;
    // The field's name stands round the whole entry box, the control's full
    // height (its rule is drawn behind it, not round it), so the field a
    // screen reader outlines, and a finger finds, is the box.
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      style: brutalFieldBaseStyle(theme).merge(words),
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: c.disabled),
      suggestionButtonBuilder: (context, take) => BrutalTakeKey(take: take),
      cursorColor: c.foreground,
      cursorWidth: 2,
      obscureText: widget.obscureText,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      onChanged: onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      selectionColor: c.signal.withValues(alpha: 0.4),
      keyboardAppearance: c.brightness,
      contextMenuBuilder: BrutalTextSelectionMenu.editable,
      selectionControls: BrutalTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: BrutalTextMagnifier.configuration,
      builder: (context, field) {
        final height = brutalGrownHeight(
          context,
          layered.minimumSize?.height ?? theme.controlHeight,
        );
        // In a field of several lines, what stands at its start is on the first
        // line and what stands at its end on the last: each is as high as a field
        // of one line.
        Widget beside(Widget child) => oneLine
            ? child
            : ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: Center(widthFactor: 1, heightFactor: 1, child: child),
              );
        final Widget entryBox = RawTextEntryBox(
          minHeight: height,
          controller: _controller,
          maxLines: widget.maxLines,
          hint:
              field.suggested != null ||
                  widget.hintText == null && widget.hint == null
              ? null
              : brutalSlot(
                  widget.hint ?? Text(widget.hintText!),
                  // A step lighter than help, so a hint never reads as typed.
                  words.copyWith(color: c.disabled),
                  (w, s) => Text(
                    w,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: s,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          child: field.editableText,
        );
        final entry = _named(
          errorText,
          widget.textDirection == null
              ? entryBox
              : Directionality(
                  textDirection: widget.textDirection!,
                  child: entryBox,
                ),
        );
        // A tap anywhere in the box focuses the words; the words' own node, the
        // box's whole height, says what the field is and takes a reader's tap.
        final box = MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.text
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _pointed = true),
          onExit: (_) => setState(() => _pointed = false),
          child: Stack(
            children: [
              Positioned.fill(
                child: BrutalRuledSurface(
                  states: {...states, if (_pointed) WidgetState.hovered},
                  decoration: face,
                  motion: BrutalTheme.of(context).motion.color,
                  child: const SizedBox.expand(),
                ),
              ),
              Padding(
                // A button with a surface is a part of the field: as high as
                // the field, its border on the field's border.
                padding: EdgeInsetsDirectional.only(
                  start: rule,
                  end: brutalHasFace(widget.suffix) ? 0 : rule,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: face.foreground),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: face.foreground),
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
                                    start: BrutalSpacing.medium,
                                  ),
                                  child: IconTheme.merge(
                                    data: IconThemeData(
                                      size: layered.iconSize ?? 20,
                                      color: widget.enabled
                                          ? c.foreground
                                          : c.disabled,
                                    ),
                                    child: beside(widget.prefixIcon!),
                                  ),
                                ),
                              Expanded(
                                child: Padding(
                                  padding:
                                      layered.padding(
                                        Directionality.of(context),
                                      ) ??
                                      const EdgeInsets.symmetric(
                                        horizontal: BrutalSpacing.medium,
                                      ),
                                  child: RawCapCenter(
                                    capHeightFactor: BrutalTheme.of(context)
                                        .capHeightFactor,
                                    child: entry,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (widget.suffix != null)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: brutalHasFace(widget.suffix)
                                  ? 0
                                  : BrutalSpacing.medium,
                            ),
                            child: DefaultTextStyle(
                              style: theme.textTheme.secondary,
                              child: beside(widget.suffix!),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
        return BrutalFieldFrame(
          labelText: widget.labelText,
          helperText: widget.helperText,
          errorText: errorText,
          label: widget.label,
          helper: widget.helper,
          error: widget.error,
          enabled: widget.enabled,
          failureLine: widget.failureLine,
          // A caller's `decorate` names the entry itself.
          semantics: widget.decorate == null,
          // Its sizes hold the box.
          child: layered.constrain(box),
        );
      },
    );
  }

  /// The input with its label for a screen reader, from
  /// [BrutalTextField.decorate] or from the field. It is a semantics node of
  /// its own, or one with the label, the help text and the error round it.
  Widget _named(String? errorText, Widget editable) => Semantics(
    container:
        widget.decorate != null ||
        (widget.labelText == null &&
            widget.label == null &&
            widget.helperText == null &&
            widget.helper == null &&
            errorText == null &&
            widget.error == null),
    child:
        widget.decorate?.call(editable) ??
        Semantics(
          label:
              widget.semanticLabel ??
              widget.labelText ??
              brutalTextOf(widget.label),
          hint: widget.hintText ?? brutalTextOf(widget.hint),
          child: editable,
        ),
  );
}
