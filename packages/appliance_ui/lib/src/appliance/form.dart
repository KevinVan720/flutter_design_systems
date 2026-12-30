import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'text_field.dart';
import 'theme.dart';

/// A form, as Flutter's `Form`. When it is submitted with errors, it shows them
/// all, gives the focus to the first field with one and tells a screen reader
/// how many there are. From then on each field is checked while the user types.
///
/// Use [ApplianceTextFormField] for text, and `RawFormField` round any other
/// control, with its error text on an `ApplianceField`. Call
/// [ApplianceForm.submit] from a button in it.
///
/// ```dart
/// ApplianceForm(onSubmitted: save, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 16, children: [ApplianceTextFormField(labelText: 'Name', validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a name' : null)]))
/// ```
class ApplianceForm extends StatelessWidget {
  /// A form with [child].
  const ApplianceForm({super.key, required this.child, this.onSubmitted});

  /// The widgets with the fields.
  final Widget child;

  /// Called by [submit] when no field has an error, after each field's
  /// `onSaved`.
  final VoidCallback? onSubmitted;

  /// Checks the form round [context], and returns true and calls [onSubmitted]
  /// when no field has an error.
  static bool submit(BuildContext context) => RawForm.of(context).submit();

  /// Gives all fields of the form round [context] their first values.
  static void reset(BuildContext context) => RawForm.of(context).reset();

  @override
  Widget build(BuildContext context) =>
      RawForm(onSubmitted: onSubmitted, child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<VoidCallback>.has('onSubmitted', onSubmitted),
    );
  }
}

/// An [ApplianceTextField] for an [ApplianceForm], as Flutter's
/// `TextFormField`. Its [validator] checks the text and returns the error text,
/// and [onSaved] gets the text when the form has no errors.
///
/// With a [controller] the first value is its text when the field was last
/// built. To empty a form, call [ApplianceForm.reset] and then clear the
/// controllers.
///
/// For a mark that an answer is needed, put it in an [ApplianceField] with
/// `required: true` and the label there.
///
/// ```dart
/// ApplianceTextFormField(labelText: 'Postcode', validator: (value) => (value ?? '').trim().isEmpty ? 'Enter a postcode' : null, onSaved: (value) => postcode = value!)
/// ```
class ApplianceTextFormField extends StatefulWidget {
  /// A text field that an [ApplianceForm] checks.
  const ApplianceTextFormField({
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
    this.suggestion,
    this.helperText,
    this.label,
    this.hint,
    this.helper,
    this.leading,
    this.trailing,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.autofillHints,
    this.inputFormatters,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.style,
  }) : assert(
         initialValue == null || controller == null,
         'the words come from initialValue or from controller, not both',
       );

  /// The controller for the text; null creates one with [initialValue]. You
  /// dispose the one you give.
  final TextEditingController? controller;

  /// The text at first, without a [controller].
  final String? initialValue;

  /// The focus node, which gets the focus when this is the first field with an
  /// error; null creates one.
  final FocusNode? focusNode;

  /// Returns the error text for the text, or null when it is right.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is submitted without errors.
  final FormFieldSetter<String>? onSaved;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter.
  final ValueChanged<String>? onFieldSubmitted;

  /// When the field is checked before the form is submitted. After a submit
  /// with errors every field is checked while the user types.
  final AutovalidateMode autovalidateMode;

  /// The label above it.
  final String? labelText;

  /// Shown while it is empty, as an example of the format.
  final String? hintText;

  /// The whole text that the user may want to type, which stands fainter after
  /// the cursor. Tab takes all of it, Alt (Ctrl on Windows) with the arrow key
  /// takes one word, and Escape hides it; on a phone there is a button. Null
  /// shows none.
  final String? suggestion;

  /// The help text under it.
  final String? helperText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget at the start, as an icon.
  final Widget? leading;

  /// A widget at the end, as a unit.
  final Widget? trailing;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// What the Enter key of the keyboard does.
  final TextInputAction? textInputAction;

  /// Whether the keyboard begins words or sentences with a capital.
  final TextCapitalization textCapitalization;

  /// Whether the text is hidden, as a password.
  final bool obscureText;

  /// What the platform can fill in.
  final Iterable<String>? autofillHints;

  /// Formatters for the text, as in [TextField].
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The largest number of lines; null has no limit.
  final int? maxLines;

  /// The least number of lines.
  final int? minLines;

  /// Its style, over [ApplianceThemeData.textFieldStyle].
  ///
  /// Also uses `iconSize`.
  final ApplianceStyle? style;

  @override
  State<ApplianceTextFormField> createState() => _ApplianceTextFormFieldState();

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
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('leading', leading, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('trailing', trailing, defaultValue: null),
      )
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
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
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
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('readOnly', value: readOnly, ifTrue: 'readOnly'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('minLines', minLines, defaultValue: null));
  }
}

class _ApplianceTextFormFieldState extends State<ApplianceTextFormField> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocus;
  FormFieldState<String>? _field;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  FocusNode get _focus =>
      widget.focusNode ??
      (_ownedFocus ??= FocusNode(debugLabel: 'ApplianceTextFormField'));

  @override
  void initState() {
    super.initState();
    _controller.addListener(_wordsChanged);
  }

  @override
  void didUpdateWidget(ApplianceTextFormField old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    (old.controller ?? _ownedController)?.removeListener(_wordsChanged);
    if (widget.controller != null) {
      _ownedController?.dispose();
      _ownedController = null;
    } else {
      _ownedController = TextEditingController.fromValue(old.controller?.value);
    }
    _controller.addListener(_wordsChanged);
    _field?.didChange(_controller.text);
  }

  @override
  void dispose() {
    _controller.removeListener(_wordsChanged);
    _ownedController?.dispose();
    _ownedFocus?.dispose();
    super.dispose();
  }

  // The field's value follows the words, however they changed (typing, the
  // app setting the controller).
  void _wordsChanged() {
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
      // A reset puts the value back; the words follow it after the frame
      // (the text field can't change under its own build).
      final value = field.value ?? '';
      if (value != _controller.text) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && field.value == value) _controller.text = value;
        });
      }
      return ApplianceTextField(
        controller: _controller,
        focusNode: _focus,
        labelText: widget.labelText,
        label: widget.label,
        hintText: widget.hintText,
        suggestion: widget.suggestion,
        hint: widget.hint,
        helperText: widget.helperText,
        helper: widget.helper,
        errorText: field.errorText,
        leading: widget.leading,
        trailing: widget.trailing,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textCapitalization: widget.textCapitalization,
        obscureText: widget.obscureText,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        maxLines: widget.maxLines,
        minLines: widget.minLines,
        style: widget.style,
        onChanged: widget.onChanged,
        onSubmitted: widget.onFieldSubmitted,
      );
    },
  );
}
