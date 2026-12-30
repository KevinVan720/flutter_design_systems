/// [StudioForm], which checks its fields together, and [StudioTextFormField].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'text_field.dart';

/// A form that checks its fields together. When [submit] finds errors, it shows
/// them all and moves the focus to the first field with one; from then on the
/// errors change as the user types.
///
/// Its fields are [StudioTextFormField]s, and any other control in a
/// `RawFormField`. Put them in a column with a `spacing` of
/// [StudioSpacing.regular].
///
/// ```dart
/// StudioForm(onSubmit: save, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: StudioSpacing.regular, children: [StudioTextFormField(labelText: 'Title', validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a title' : null)]))
/// ```
class StudioForm extends StatelessWidget {
  /// A form with [child].
  const StudioForm({super.key, required this.child, this.onSubmit});

  /// The fields and what stands round them.
  final Widget child;

  /// Called by [submit] when no field has an error, after each field's
  /// `onSaved`.
  final VoidCallback? onSubmit;

  /// Checks the form above [context]. When no field has an error, it calls
  /// [onSubmit] and returns true.
  static bool submit(BuildContext context) => RawForm.of(context).submit();

  /// Puts the fields of the form above [context] back to their first values.
  static void reset(BuildContext context) => RawForm.of(context).reset();

  @override
  Widget build(BuildContext context) =>
      RawForm(onSubmitted: onSubmit, child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(ObjectFlagProperty<VoidCallback>.has('onSubmit', onSubmit));
  }
}

/// A [StudioTextField] in a [StudioForm]. [validator] checks its text and
/// returns the error to show, or null.
///
/// ```dart
/// StudioTextFormField(labelText: 'Title', validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a title' : null, onSaved: (value) => title = value!)
/// ```
class StudioTextFormField extends StatefulWidget {
  /// A text field for a [StudioForm].
  const StudioTextFormField({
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
    this.label,
    this.hint,
    this.helper,
    this.prefixIcon,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.inputFormatters,
    this.autofillHints,
    this.maxLines = 1,
    this.minLines,
  }) : assert(
         initialValue == null || controller == null,
         'the text comes from initialValue or from controller, not both',
       );

  /// The text; null creates a controller with [initialValue].
  /// [StudioForm.reset] puts back the text it had when the field was last
  /// built.
  final TextEditingController? controller;

  /// The text at first, without a [controller].
  final String? initialValue;

  /// The focus node; null creates one. The form moves the focus here when this
  /// is the first field with an error.
  final FocusNode? focusNode;

  /// Returns the error for a text, or null when there is none.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is submitted and no field has an error.
  final FormFieldSetter<String>? onSaved;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the text is submitted.
  final ValueChanged<String>? onFieldSubmitted;

  /// When the field checks its text before the form is submitted. After that
  /// found an error, all fields check as the user types.
  final AutovalidateMode autovalidateMode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// An icon at the start.
  final Widget? prefixIcon;

  /// Whether it can be used.
  final bool enabled;

  /// Whether its text can be selected and copied but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// The keyboard it opens on a phone.
  final TextInputType? keyboardType;

  /// What the Enter key of a phone's keyboard does.
  final TextInputAction? textInputAction;

  /// Which letters a phone's keyboard makes capitals.
  final TextCapitalization textCapitalization;

  /// What can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill can put in.
  final Iterable<String>? autofillHints;

  /// The most lines it grows to; null sets no limit.
  final int? maxLines;

  /// The least number of lines it is high.
  final int? minLines;

  @override
  State<StudioTextFormField> createState() => _StudioTextFormFieldState();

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
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(
        FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'),
      );
  }
}

class _StudioTextFormFieldState extends State<StudioTextFormField> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocus;
  FormFieldState<String>? _field;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownedFocus ??= FocusNode(debugLabel: 'StudioTextFormField'));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_textChanged);
  }

  @override
  void didUpdateWidget(StudioTextFormField old) {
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

  // The field's value follows the text, however it changed (typing, the app
  // setting the controller).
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
      return StudioTextField(
        controller: _controller,
        focusNode: _focus,
        labelText: widget.labelText,
        hintText: widget.hintText,
        helperText: widget.helperText,
        errorText: field.errorText,
        label: widget.label,
        hint: widget.hint,
        helper: widget.helper,
        prefixIcon: widget.prefixIcon,
        onChanged: widget.onChanged,
        onSubmitted: widget.onFieldSubmitted,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        inputFormatters: widget.inputFormatters,
        autofillHints: widget.autofillHints,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
      );
    },
  );
}
