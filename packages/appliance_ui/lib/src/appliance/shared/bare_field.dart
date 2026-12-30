/// A line of text to edit, for components that draw the field round it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';
import 'slot.dart';
import 'field_text.dart';
import '../text_selection.dart';

/// A line of text to edit without a field round it.
class ApplianceBareField extends StatelessWidget {
  /// A line with the text of [controller].
  const ApplianceBareField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.minHeight,
    this.hint,
    this.hintWidget,
    this.semanticLabel,
    this.expanded,
    this.enabled = true,
    this.onChanged,
    this.onEditingComplete,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.textStyle,
  });

  /// The controller for the text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// The height in which the line is centred.
  final double minHeight;

  /// Shown while it is empty.
  final String? hint;

  /// A widget in place of [hint].
  final Widget? hintWidget;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether its list is open, for a screen reader; null when it has none.
  final bool? expanded;

  /// Whether it can be used.
  final bool enabled;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with Enter; the field keeps the focus. A `onSubmitted` would lose
  /// what is typed next on the web.
  final VoidCallback? onEditingComplete;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// What the Enter key of the keyboard does.
  final TextInputAction? textInputAction;

  /// Formatters for the text, as in [TextField].
  final List<TextInputFormatter>? inputFormatters;

  /// The text style, over that of running text.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body
        .copyWith(color: enabled ? c.text : c.textDisabled)
        .merge(textStyle);
    // A node of its own: the words' render object is no semantics boundary,
    // so without one the entry's flags and name land on whatever node holds
    // it (the well round a lens, a page's column).
    return Semantics(
      container: true,
      child: Semantics(
        label: semanticLabel,
        expanded: expanded,
        child: RawTextEntryBox(
          minHeight: minHeight,
          controller: controller,
          maxLines: 1,
          hint: applianceHint(
            hintWidget,
            hint,
            words.copyWith(color: c.textMuted),
          ),
          child: RawTextField(
            controller: controller,
            focusNode: focusNode,
            style: applianceFieldBaseStyle(theme).merge(words),
            cursorColor: c.signal,
            cursorWidth: 2,
            enabled: enabled,
            onChanged: onChanged,
            onEditingComplete: onEditingComplete,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            selectionColor: c.signal.withValues(alpha: 0.3),
            keyboardAppearance: c.brightness,
            contextMenuBuilder: ApplianceTextSelectionMenu.editable,
            selectionControls: ApplianceTextSelectionControls.forPlatform(
              defaultTargetPlatform,
            ),
            magnifierConfiguration: ApplianceTextMagnifier.configuration,
          ),
        ),
      ),
    );
  }
}
