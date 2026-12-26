import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../editing.dart';
import '../theme.dart';
import 'take_key.dart';

/// A text input in Ledger's type, its [hintText] shown while it is
/// empty, one line unless [maxLines] says it may grow. Plumbing of the
/// fields and the composer; pages never place one.
class LedgerTextInput extends StatefulWidget {
  /// A text input set in [style].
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

  /// The text's style.
  final TextStyle style;

  /// The placeholder's style.
  final TextStyle hintStyle;

  /// The text typed; the input makes its own when none is given, and never
  /// disposes one it was given.
  final TextEditingController? controller;

  /// What stands while the input is empty.
  final String? hintText;

  /// How the text could go on, whole, from its first letter: while the caret is
  /// at the end, what it adds stands after it, fainter. Tab takes it all, Alt
  /// (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the
  /// same letters goes on with it. On a phone a small button beside it takes it.
  /// Null: none.
  final String? suggestion;

  /// Called with the text as they are typed.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the keyboard submits them; the input gives
  /// up the focus.
  final ValueChanged<String>? onSubmitted;

  /// Called on the keyboard's action key in place of the input giving up the
  /// focus. An input that keeps the focus takes the action here, never in
  /// [onSubmitted] too: told of a submit while it keeps the focus, it
  /// restarts its text input, and a browser's then takes no typing.
  final VoidCallback? onEditingComplete;

  /// The input's focus; never disposed when given.
  final FocusNode? focusNode;

  /// Whether the input takes the focus when it first stands.
  final bool autofocus;

  /// The keyboard the input asks for.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// The space round the text that takes a tap as the text does.
  final EdgeInsets padding;

  /// How many lines it grows to; 1 keeps it to one.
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
