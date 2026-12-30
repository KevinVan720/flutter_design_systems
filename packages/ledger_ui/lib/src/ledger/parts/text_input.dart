import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../editing.dart';
import '../theme.dart';
import 'take_key.dart';

/// What is typed in, inside a text field.
class LedgerTextInput extends StatefulWidget {
  /// An input in [style].
  const LedgerTextInput({
    required this.style,
    required this.hintStyle,
    this.controller,
    this.hintText,
    this.suggestion,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.focusNode,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  /// The text style.
  final TextStyle style;

  /// The text style of [hintText].
  final TextStyle hintStyle;

  /// The text controller; null creates one.
  final TextEditingController? controller;

  /// Shown while it is empty.
  final String? hintText;

  /// The whole text as it could go on; see [LedgerTextField.suggestion].
  final String? suggestion;

  /// Called with the new text.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the keyboard's action button is pressed. The
  /// input then loses the focus.
  final ValueChanged<String>? onSubmitted;

  /// Called when the keyboard's action button is pressed. The input keeps the
  /// focus then.
  final VoidCallback? onEditingComplete;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// The space around the text; pressing it is pressing the text.
  final EdgeInsets padding;

  /// The number of lines it grows to.
  final int maxLines;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('style', style))
      ..add(DiagnosticsProperty<TextStyle>('hintStyle', hintStyle))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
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
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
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
      ..add(IntProperty('maxLines', maxLines))
      ..add(
        DiagnosticsProperty<EdgeInsets>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      );
  }

  @override
  State<LedgerTextInput> createState() => _LedgerTextInputState();
}

class _LedgerTextInputState extends State<LedgerTextInput> {
  TextEditingController? _own;
  FocusNode? _ownFocus;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void didUpdateWidget(LedgerTextInput old) {
    super.didUpdateWidget(old);
    // Flutter's TextField's swap: the words carry over when the caller
    // takes its controller back, and the input's own goes when one comes.
    if (widget.controller == null && old.controller != null) {
      _own = TextEditingController.fromValue(old.controller!.value);
    } else if (widget.controller != null && old.controller == null) {
      _own?.dispose();
      _own = null;
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final hint = widget.hintText;
    return RawTextField(
      controller: _controller,
      focusNode: _focus,
      autofocus: widget.autofocus,
      style: widget.style,
      cursorColor: t.textPrimary,
      selectionColor: t.accentSubtle,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      keyboardAppearance: t.brightness,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      minLines: 1,
      maxLines: widget.maxLines,
      contextMenuBuilder: LedgerTextContextMenu.editable,
      selectionControls: LedgerTextSelectionControls.of(
        RawPlatformScope.of(context),
      ),
      magnifierConfiguration: LedgerTextMagnifier.configuration,
      suggestion: widget.suggestion,
      suggestionStyle: TextStyle(color: t.textTertiary),
      suggestionButtonBuilder: (context, take) => LedgerTakeKey(take: take),
      builder: (context, field) => Padding(
        padding: widget.padding,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            // Suggested words stand where the hint would.
            if (hint != null && field.isEmpty)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: Text(
                    hint,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: widget.hintStyle,
                  ),
                ),
              ),
            field.editableText,
          ],
        ),
      ),
    );
  }
}
