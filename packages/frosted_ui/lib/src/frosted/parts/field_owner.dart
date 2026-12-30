import 'package:flutter/widgets.dart';

/// The controller and the focus node of a text control: those of your app, or
/// its own. When the `value` changes from outside, the text follows. For
/// Frosted's own components.
mixin FrostedFieldOwner<T extends StatefulWidget> on State<T> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;

  /// The controller from the widget, if there is one.
  TextEditingController? controllerOf(T widget);

  /// The value from the widget, if your app keeps the text.
  String? valueOf(T widget);

  /// The focus node from the widget, if there is one.
  FocusNode? focusNodeOf(T widget);

  /// The controller that is used.
  TextEditingController get fieldController =>
      controllerOf(widget) ??
      (_ownController ??= TextEditingController(text: valueOf(widget) ?? ''));

  /// The focus node that is used.
  FocusNode get fieldFocus =>
      focusNodeOf(widget) ?? (_ownFocus ??= FocusNode());

  /// Builds the control again when the focus changes.
  void _onFocus() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    fieldFocus.addListener(_onFocus);
    fieldController.addListener(_onText);
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(T oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (focusNodeOf(oldWidget) != focusNodeOf(widget)) {
      (focusNodeOf(oldWidget) ?? _ownFocus)?.removeListener(_onFocus);
      fieldFocus.addListener(_onFocus);
    }
    if (controllerOf(oldWidget) != controllerOf(widget)) {
      (controllerOf(oldWidget) ?? _ownController)?.removeListener(_onText);
      fieldController.addListener(_onText);
    }
    final value = valueOf(widget);
    if (controllerOf(widget) == null &&
        value != null &&
        value != valueOf(oldWidget) &&
        value != fieldController.text) {
      fieldController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  @override
  void dispose() {
    fieldFocus.removeListener(_onFocus);
    fieldController.removeListener(_onText);
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }
}
