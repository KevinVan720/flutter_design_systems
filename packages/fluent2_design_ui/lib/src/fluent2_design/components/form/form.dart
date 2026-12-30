/// A form that checks its fields together, and a text field for it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/measure.dart';
import '../../theme.dart';
import '../field/field.dart';
import '../input/field_core.dart';
import '../input/input.dart';
import '../../styled.dart';
import '../../parts/words.dart';

/// Checks its fields together. When something is wrong on [submit], every field
/// shows its error and the first wrong one gets the focus.
///
/// Use [Fluent2TextFormField] for text. Put any other control in a
/// `RawFormField` and pass its `errorText` to a [Fluent2FormField]. The form
/// draws nothing; lay the fields out in a column with 16 between them.
///
/// ```dart
/// Fluent2Form(onSubmitted: save, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Fluent2Spacing.l, children: [Fluent2TextFormField(labelText: 'Title', required: true, validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a title' : null)]))
/// ```
class Fluent2Form extends StatelessWidget {
  /// A form around [child].
  const Fluent2Form({super.key, required this.child, this.onSubmitted});

  /// The fields.
  final Widget child;

  /// Called by [submit] when every field is fine, after each field's
  /// `onSaved`.
  final VoidCallback? onSubmitted;

  /// Checks the form around [context]. If every field is fine it calls
  /// [onSubmitted] and returns true.
  static bool submit(BuildContext context) => RawForm.of(context).submit();

  /// Sets the fields of the form around [context] back to their first values.
  static void reset(BuildContext context) => RawForm.of(context).reset();

  @override
  Widget build(BuildContext context) => RawForm(
    onSubmitted: onSubmitted,
    child: Fluent2FormColumn(child: child),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<VoidCallback>.has('onSubmitted', onSubmitted),
    );
  }
}

/// A [Fluent2TextField] with a label and error text for a [Fluent2Form], like
/// Flutter's `TextFormField`.
///
/// [Fluent2Form.reset] brings back the first text: [initialValue], or what
/// [controller] held when the field was built.
///
/// ```dart
/// Fluent2TextFormField(labelText: 'Title', required: true, validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a title' : null, onSaved: (value) => title = value!)
/// ```
class Fluent2TextFormField extends StatefulWidget {
  /// A text field for a form. Give it an [initialValue] or a [controller], not
  /// both.
  const Fluent2TextFormField({
    this.style,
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
    this.label,
    this.hintText,
    this.hint,
    this.helperText,
    this.helper,
    this.required = false,
    this.prefixIcon,
    this.password = false,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.size = Fluent2InputSize.medium,
    this.appearance = Fluent2InputAppearance.outline,
  }) : assert(
         initialValue == null || controller == null,
         'the text comes from initialValue or from controller, not both',
       );

  /// The controller of the text; null creates one with [initialValue].
  final TextEditingController? controller;

  /// The first text, without a [controller].
  final String? initialValue;

  /// The focus node; null creates one. The form focuses the first field that is
  /// wrong.
  final FocusNode? focusNode;

  /// Returns what is wrong with the text, or null when it is fine.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is submitted and every field is fine.
  final FormFieldSetter<String>? onSaved;

  /// Called with the text whenever it changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user submits it with the keyboard.
  final ValueChanged<String>? onFieldSubmitted;

  /// When the field checks itself before the form is submitted. After a failed
  /// submit it is checked on every change.
  final AutovalidateMode autovalidateMode;

  /// The label above it.
  final String? labelText;

  /// Shown instead of [labelText]; see [Fluent2FormField.label].
  final Widget? label;

  /// Shown while it is empty.
  final String? hintText;

  /// Shown instead of [hintText]; see [Fluent2TextField.hint].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// Shown instead of [helperText]; see [Fluent2FormField.helper].
  final Widget? helper;

  /// Whether a red asterisk shows that the field is required. The check itself
  /// is up to [validator].
  final bool required;

  /// An icon at the start.
  final Widget? prefixIcon;

  /// Whether it hides what is typed, with a button that shows it.
  final bool password;

  /// Whether the text can be selected and copied but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The action of the keyboard's enter key.
  final TextInputAction? textInputAction;

  /// Limits or changes what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// The height: 24, 32 or 40.
  final Fluent2InputSize size;

  /// How its box is drawn.
  final Fluent2InputAppearance appearance;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.textField].
  final Fluent2Style? style;

  @override
  State<Fluent2TextFormField> createState() => _Fluent2TextFormFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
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
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onFieldSubmitted',
          onFieldSubmitted,
        ),
      )
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: AutovalidateMode.disabled,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(fluent2WidgetProperty('hint', hint, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(fluent2WidgetProperty('helper', helper, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'))
      ..add(fluent2WidgetProperty('prefixIcon', prefixIcon))
      ..add(FlagProperty('password', value: password, ifTrue: 'password'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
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
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputSize>(
          'size',
          size,
          defaultValue: Fluent2InputSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2InputAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2InputAppearance.outline,
        ),
      );
  }
}

class _Fluent2TextFormFieldState extends State<Fluent2TextFormField> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocus;
  FormFieldState<String>? _field;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownedFocus ??= FocusNode(debugLabel: 'Fluent2TextFormField'));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_textChanged);
  }

  @override
  void didUpdateWidget(Fluent2TextFormField old) {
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
  // app setting the controller).
  void _textChanged() {
    final field = _field;
    if (field != null && field.value != _controller.text) {
      field.didChange(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [widget.style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) => RawFormField<String>(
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
      return Fluent2FormField(
        labelText: widget.labelText,
        label: widget.label,
        required: widget.required,
        helperText: widget.helperText,
        helper: widget.helper,
        validationMessage: field.errorText,
        size: widget.size,
        child: Fluent2TextField(
          controller: _controller,
          focusNode: _focus,
          hintText: widget.hintText,
          hint: widget.hint,
          prefixIcon: widget.prefixIcon,
          password: widget.password,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          inputFormatters: widget.inputFormatters,
          size: widget.size,
          appearance: widget.appearance,
          onChanged: widget.onChanged,
          onSubmitted: widget.onFieldSubmitted,
        ),
      );
    },
  );
}
