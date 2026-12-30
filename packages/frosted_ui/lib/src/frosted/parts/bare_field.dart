import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../editing.dart';
import '../theme.dart';
import 'cap.dart';
import 'field_text.dart';
import 'hit_slop.dart';
import 'words.dart';

/// A line of text to edit without a background, for controls that draw their
/// own round it, as an input group. For Frosted's own components.
class FrostedBareField extends StatelessWidget {
  /// A field with a [controller] and a [focusNode].
  const FrostedBareField({
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.hint,
    this.labelText,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.ownNode = true,
    super.key,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// The text while it is empty.
  final String? hintText;

  /// A widget instead of [hintText].
  final Widget? hint;

  /// Its name for a screen reader.
  final String? labelText;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on Enter, after which the field loses the focus.
  final ValueChanged<String>? onSubmitted;

  /// Called on Enter instead of [onSubmitted], and the field keeps the focus,
  /// as in a list of tags. Don't give both: in a browser nothing could be typed
  /// after Enter then.
  final VoidCallback? onEditingComplete;

  /// Whether the text is hidden, as a password.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it gets the focus when it first appears.
  final bool autofocus;

  /// The kind of on-screen keyboard.
  final TextInputType? keyboardType;

  /// The action button of the on-screen keyboard.
  final TextInputAction? textInputAction;

  /// What the platform may fill in.
  final Iterable<String>? autofillHints;

  /// The formatters of the text.
  final List<TextInputFormatter>? inputFormatters;

  /// The alignment of the text.
  final TextAlign textAlign;

  /// Whether a screen reader reads the line itself as the field
  /// ([FrostedFieldTarget.ownNode]). False is for a field that already has a
  /// name.
  final bool ownNode;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final style = t.textTheme.bodyLarge.line(19.2).c(t.colorScheme.textPrimary);
    return FrostedFieldTarget(
      label: labelText,
      ownNode: ownNode,
      child: frostedOpenEntry(
        context,
        DefaultTextStyle(
          style: frostedMaterialBodyStyle(t),
          child: frostedCapCentredEntry(
            style,
            RawTextField(
              contextMenuBuilder: FrostedTextContextMenu.editable,
              selectionControls: FrostedTextSelectionControls.of(
                RawPlatformScope.of(context),
              ),
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              enabled: enabled,
              obscureText: obscureText,
              autofillHints: autofillHints,
              inputFormatters: inputFormatters,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textAlign: textAlign,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              onEditingComplete: onEditingComplete,
              style: frostedFieldBaseStyle(t).merge(style),
              cursorColor: t.colorScheme.textPrimary,
              selectionColor: t.colorScheme.accent.withValues(alpha: 0.3),
              keyboardAppearance: t.brightness,
              magnifierConfiguration: FrostedTextMagnifier.configuration,
              hintText: hint == null ? hintText : frostedPlainText(hint),
              builder: frostedFieldHint(
                t,
                hintText: hintText,
                hint: hint,
                style: style,
                hintStyle: style.c(t.colorScheme.textTertiary),
                textAlign: textAlign,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>('controller', controller),
      )
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(StringProperty('hintText', hintText))
      ..add(DiagnosticsProperty<Widget>('hint', hint, defaultValue: null))
      ..add(StringProperty('labelText', labelText))
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>?>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback?>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(DiagnosticsProperty<bool>('obscureText', obscureText))
      ..add(DiagnosticsProperty<bool>('enabled', enabled))
      ..add(DiagnosticsProperty<bool>('autofocus', autofocus))
      ..add(DiagnosticsProperty<TextInputType>('keyboardType', keyboardType))
      ..add(
        DiagnosticsProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
        ),
      )
      ..add(IterableProperty<String>('autofillHints', autofillHints))
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
        ),
      )
      ..add(DiagnosticsProperty<TextAlign>('textAlign', textAlign))
      ..add(DiagnosticsProperty<bool>('ownNode', ownNode));
  }
}

/// Tells a text field whether the list that it opens is open, so that a screen
/// reader reads it as expanded or collapsed. For Frosted's own components.
class FrostedEntryOpen extends InheritedWidget {
  /// Marks the text field in [child] as one whose list is [open] or closed.
  const FrostedEntryOpen({required this.open, required super.child, super.key});

  /// Whether the list is open.
  final bool open;

  /// Whether the list of the text field at [context] is open; null when it has
  /// none.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedEntryOpen>()?.open;

  @override
  bool updateShouldNotify(FrostedEntryOpen oldWidget) => open != oldWidget.open;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('open', open));
  }
}

/// Adds to [entry] whether its list is open, inside a [FrostedEntryOpen]. For
/// Frosted's own components.
Widget frostedOpenEntry(BuildContext context, Widget entry) {
  final open = FrostedEntryOpen.maybeOf(context);
  return open == null ? entry : Semantics(expanded: open, child: entry);
}
