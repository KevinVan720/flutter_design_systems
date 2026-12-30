/// A label, help text and error for any control, and a form that checks its
/// fields.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../chrome_metrics.dart';
import '../helpers/field.dart';
import '../helpers/slots.dart';
import '../localizations.dart';
import '../theme.dart';
import '../helpers/message_reveal.dart';
import 'input.dart';
import 'rating.dart' show MinimalRating;
import 'segmented.dart' show MinimalSegmentedButton;
import 'slider.dart' show MinimalSlider;
import 'toggle.dart' show MinimalSwitch;

/// A label, help text and error around a control that has none, such as a
/// select or a slider. A [MinimalTextField] has its own.
///
/// Set [group] for a group of radios. A screen reader reads the label as the
/// control's name, so the control needs none.
///
/// ```dart
/// MinimalFormField(labelText: 'Plan', helperText: 'You can change it later', group: true, child: MinimalRadioGroup<String>(value: plan, onChanged: setPlan, options: const [MinimalRadioOption(value: 'free', label: Text('Free')), MinimalRadioOption(value: 'pro', label: Text('Pro'))]))
/// ```
class MinimalFormField extends StatelessWidget {
  /// A label, help text and error for [child].
  const MinimalFormField({
    super.key,
    required this.child,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.group = false,
  });

  /// The control.
  final Widget child;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it has to be filled in: it shows an asterisk after the label. Your
  /// app checks the value.
  final bool required;

  /// Whether it looks enabled. Disable the control in it too.
  final bool enabled;

  /// The control's focus node, so that pressing the label moves the focus to
  /// it.
  final FocusNode? focusNode;

  /// Whether [child] is a group of controls, such as radios, and not one
  /// control.
  final bool group;

  // The name a control gives its own node, seen through the wrappers a form
  // puts round a control.
  static String? _ownName(Widget w) => switch (w) {
    MinimalSlider(:final label) ||
    MinimalSwitch(:final label) => minimalSlotText(label),
    MinimalRating(:final semanticLabel) ||
    MinimalSegmentedButton(:final semanticLabel) => semanticLabel,
    Align(:final child?) ||
    Padding(:final child?) ||
    SizedBox(:final child?) ||
    ConstrainedBox(:final child?) => _ownName(child),
    _ => null,
  };

  // A control that already says the label's words: the field draws the label
  // but does not say it, so it is read once, not "Depth, Depth".
  bool get _labelSaid {
    final own = _ownName(child)?.trim().toLowerCase();
    return own != null &&
        own.isNotEmpty &&
        own == labelText?.trim().toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = MinimalLocalizations.of(context);
    final field = RawInputDecorator(
      labelText: _labelSaid ? null : labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      mergeSemantics: !group,
      requiredHint: words.required,
      child: child,
      builder: (context, parts) {
        final words = labelText;
        // Unsaid by the field, the label is drawn here, silent and taking a
        // tap to the control as the field's does.
        final name =
            parts.label ??
            (words == null
                ? null
                : ExcludeSemantics(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: parts.enabled ? focusNode?.requestFocus : null,
                      child: Text(words),
                    ),
                  ));
        final helperText = parts.helper;
        final wrong = parts.error;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (name != null) ...[
              DefaultTextStyle(
                style: t.caption.medium.c(t.foreground),
                child: Row(
                  children: [
                    Flexible(child: name),
                    if (parts.required)
                      ExcludeSemantics(
                        child: Text(
                          ' *',
                          style: t.caption.medium.c(t.textTertiary),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
            ],
            MinimalFieldErrorScope(wrong: wrong != null, child: parts.control),
            // The line grows open and fades in (and out), never jumps.
            MinimalMessageReveal(
              id: parts.errorText,
              child: !(wrong != null || helperText != null)
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(
                        top: MinimalChromeMetrics.iconGap,
                      ),
                      child: DefaultTextStyle(
                        style: t.caption.c(
                          wrong != null ? t.destructiveText : t.mutedForeground,
                        ),
                        child: (wrong ?? helperText)!,
                      ),
                    ),
            ),
          ],
        );
      },
    );
    return enabled ? field : Opacity(opacity: t.disabledOpacity, child: field);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('group', value: group, ifTrue: 'group'));
  }
}

/// A form that checks its fields when it is submitted. If one is wrong, every
/// error shows and the focus moves to the first.
///
/// Use a [MinimalTextFormField] for text and ui_core's `RawFormField` for other
/// controls. Call [submit] and [reset] with a context below the form, as from a
/// `Builder`:
///
/// ```dart
/// MinimalForm(
///   onSubmitted: save,
///   child: Column(
///     crossAxisAlignment: CrossAxisAlignment.stretch,
///     spacing: MinimalSpacing.s16,
///     children: [
///       MinimalTextFormField(
///         controller: titleController,
///         labelText: 'Title',
///         required: true,
///       ),
///       Builder(
///         builder: (context) => MinimalButton(
///           onPressed: () => MinimalForm.submit(context),
///           child: const Text('Save'),
///         ),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// To empty the form after saving, reset it and clear the controllers:
///
/// ```dart
/// Builder(
///   builder: (context) => MinimalButton(
///     onPressed: () {
///       if (MinimalForm.submit(context)) {
///         MinimalForm.reset(context);
///         titleController.clear();
///       }
///     },
///     child: const Text('Add'),
///   ),
/// )
/// ```
///
/// A form of one field:
///
/// ```dart
/// MinimalForm(onSubmitted: save, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: MinimalSpacing.s16, children: [MinimalTextFormField(labelText: 'Title', required: true, validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a title' : null)]))
/// ```
class MinimalForm extends StatelessWidget {
  /// A form with the fields in [child].
  const MinimalForm({super.key, required this.child, this.onSubmitted});

  /// The fields, in any layout.
  final Widget child;

  /// Called by [submit] when every field is right, after each field's
  /// `onSaved`.
  final VoidCallback? onSubmitted;

  /// Checks the form above [context]. If every field is right, it calls
  /// [onSubmitted] and returns true.
  static bool submit(BuildContext context) => RawForm.of(context).submit();

  /// Sets the fields of the form above [context] back to their first values and
  /// removes the errors.
  static void reset(BuildContext context) => RawForm.of(context).reset();

  @override
  Widget build(BuildContext context) {
    final words = MinimalLocalizations.of(context);
    return RawForm(
      onSubmitted: onSubmitted,
      problemsMessage: words.fieldsNeedAttention,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<VoidCallback>.has('onSubmitted', onSubmitted),
    );
  }
}

/// A [MinimalTextField] for a [MinimalForm], as `TextFormField` is in Material:
/// [validator] returns the error text and [onSaved] receives the text.
///
/// Give either a [controller] or an [initialValue]. Resetting the form brings
/// back the first text, also in the controller; to empty the field, clear the
/// controller after that.
///
/// ```dart
/// MinimalTextFormField(labelText: 'Title', required: true, validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a title' : null, onSaved: (value) => title = value!)
/// ```
class MinimalTextFormField extends StatefulWidget {
  /// A text field that belongs to its form.
  const MinimalTextFormField({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.validator,
    this.onSaved,
    this.onChanged,
    this.onFieldSubmitted,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.labelText,
    this.hintText,
    this.helperText,
    this.required = false,
    this.icon,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.mono = false,
    this.suffix,
    this.clearable = false,
    this.style,
  }) : assert(
         initialValue == null || controller == null,
         'the text comes from initialValue or from controller, not both',
       );

  /// The text; null creates a controller that starts with [initialValue].
  final TextEditingController? controller;

  /// The first text, when there is no [controller].
  final String? initialValue;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Returns the error text, or null when the text is right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is submitted and every field is right.
  final FormFieldSetter<String>? onSaved;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onFieldSubmitted;

  /// When the field checks its text by itself. After a failed submit it always
  /// does so while the text changes.
  final AutovalidateMode autovalidateMode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// Whether it has to be filled in: it shows an asterisk after the label. The
  /// check is [validator]'s.
  final bool required;

  /// An icon at the start.
  final Widget? icon;

  /// Whether it can be used.
  final bool enabled;

  /// {@macro minimal.readOnly}
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// The most lines it grows to.
  final int maxLines;

  /// The fewest lines it shows; [maxLines] when null.
  final int? minLines;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// {@macro minimal.textInputAction}
  final TextInputAction? textInputAction;

  /// How text is capitalised while typing.
  final TextCapitalization textCapitalization;

  /// What autofill can offer.
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the text is in Geist Mono, for a number, an id or a time.
  final bool mono;

  /// Something at the end, such as a unit.
  final Widget? suffix;

  /// Whether it has a clear button while it holds text.
  final bool clearable;

  /// Its style, over [MinimalComponentThemes.textField].
  ///
  /// Doesn't use `foregroundColor`, `overlayColor` and `tapTargetSize`.
  final MinimalStyle? style;

  @override
  State<MinimalTextFormField> createState() => _MinimalTextFormFieldState();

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
      ..add(StringProperty('initialValue', initialValue, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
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
          defaultValue: AutovalidateMode.disabled,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onFieldSubmitted',
          onFieldSubmitted,
        ),
      )
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('minLines', minLines, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextCapitalization>(
          'textCapitalization',
          textCapitalization,
          defaultValue: TextCapitalization.none,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('mono', value: mono, ifTrue: 'mono'))
      ..add(DiagnosticsProperty<Widget>('suffix', suffix, defaultValue: null))
      ..add(FlagProperty('clearable', value: clearable, ifTrue: 'clearable'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalTextFormFieldState extends State<MinimalTextFormField> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocus;
  FormFieldState<String>? _field;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownedFocus ??= FocusNode(debugLabel: 'MinimalTextFormField'));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_textChanged);
  }

  @override
  void didUpdateWidget(MinimalTextFormField old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    (old.controller ?? _ownedController)?.removeListener(_textChanged);
    if (widget.controller != null) {
      _ownedController?.dispose();
      _ownedController = null;
    } else {
      _ownedController = TextEditingController.fromValue(old.controller?.value);
    }
    _controller.addListener(_textChanged);
    _field?.didChange(_controller.text);
  }

  @override
  void dispose() {
    _controller.removeListener(_textChanged);
    _ownedController?.dispose();
    _ownedFocus?.dispose();
    super.dispose();
  }

  // The field's value follows the text, however it changed (typing, the
  // clear glyph, the app setting the controller).
  void _textChanged() {
    final field = _field;
    if (field != null && field.value != _controller.text) {
      field.didChange(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) => RawFormField<String>(
    initialValue: widget.controller?.text ?? widget.initialValue ?? '',
    focusNode: _focus,
    validator: widget.validator,
    onSaved: widget.onSaved,
    autovalidateMode: widget.autovalidateMode,
    enabled: widget.enabled,
    builder: (field) {
      _field = field;
      // A reset puts the value back; the text follows it after the frame
      // (the text field can't change under its own build).
      final value = field.value ?? '';
      if (value != _controller.text) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && field.value == value) _controller.text = value;
        });
      }
      return MinimalTextField(
        controller: _controller,
        focusNode: _focus,
        labelText: widget.labelText,
        hintText: widget.hintText,
        helperText: widget.helperText,
        errorText: field.errorText,
        required: widget.required,
        icon: widget.icon,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        obscureText: widget.obscureText,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        mono: widget.mono,
        suffix: widget.suffix,
        clearable: widget.clearable,
        style: widget.style,
        onChanged: widget.onChanged,
        onSubmitted: widget.onFieldSubmitted,
      );
    },
  );
}
