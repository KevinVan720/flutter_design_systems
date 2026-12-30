/// What the fields share: their background and the text input.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../fonts.dart';
import '../surface.dart';
import '../text_selection.dart';
import '../theme.dart';
import 'content.dart';
import 'corners.dart';
import 'error_well.dart';
import 'field_text.dart';
import 'glaze_state.dart';

/// A field's background for its [states], in [fill] and [edge] when a style
/// gives them, and with [glossErrorWell] for an error.
GlossSurfaceDecoration glossEntryDecoration(
  GlossThemeData theme,
  Set<WidgetState> states, {
  Color? fill,
  Color? edge,
  double? radius,
}) {
  final c = theme.colors;
  final error = states.contains(WidgetState.error);
  final enabled = !states.contains(WidgetState.disabled);
  final focused = states.contains(WidgetState.focused);
  var face = GlossSurfaceDecoration.well(
    c,
    radius: radius ?? glossCorner(theme, RawCorner.small),
  );
  if (fill != null) face = face.glazed(fill);
  // Focused, the well lights jade from inside, as a switch's slot does:
  // its rim and a glow up from its foot, so the field with the keys is
  // found at a glance; the one mark, no streak of reflected light along
  // its floor too. In error no rim of its own: the ruby gel under its
  // glaze, and focused, the red light glowing up from its foot.
  final lit = focused && !error;
  return glossErrorWell(
    face.copyWith(
      foreground: enabled ? c.text : c.textDisabled,
      edge: edge ?? (lit ? c.focus : null),
      glow: lit ? glossFocusGlow(c) : null,
      lift: enabled ? -1 : -0.45,
      focus: c.focus.withValues(alpha: 0),
    ),
    c,
    error: error,
    focused: focused,
  );
}

/// The text input of Gloss's fields.
class GlossEntryText extends StatelessWidget {
  /// An input with [controller] and [focusNode].
  const GlossEntryText({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hint,
    this.hintWidget,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.autofillHints,
    this.semanticLabel,
    this.textStyle,
    this.minHeight,
    this.expanded,
  });

  /// The text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Shown while the field is empty.
  final String? hint;

  /// A widget shown while the field is empty.
  final Widget? hintWidget;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called on Enter, for a field that then loses the focus.
  final ValueChanged<String>? onSubmitted;

  /// Called on Enter, for a field that keeps the focus. Don't give it with
  /// [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What autofill may offer.
  final Iterable<String>? autofillHints;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Over Gloss's body style.
  final TextStyle? textStyle;

  /// The height a tap reaches, with the line centred in it; a control's height
  /// when null.
  final double? minHeight;

  /// Whether its list of options is open; null for a field without one.
  final bool? expanded;

  @override
  Widget build(BuildContext context) {
    assert(
      onSubmitted == null || onEditingComplete == null,
      'A field takes Enter in onSubmitted (it gives up the focus) or in '
      'onEditingComplete (it keeps it), never both.',
    );
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme.body
        .merge(textStyle)
        .copyWith(color: enabled ? c.text : c.textDisabled);
    return RawCapCenter(
      capHeightFactor: glossCapHeightFactor,
      child: RawTextEntryBox(
        minHeight: minHeight ?? glossGrownHeight(context, theme.controlHeight),
        controller: controller,
        hint: hintWidget != null
            ? glossContent(
                hintWidget!,
                style: words.copyWith(color: c.textSecondary),
              )
            : hint == null
            ? null
            : Text(
                hint!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: words.copyWith(color: c.textSecondary),
              ),
        child: Semantics(
          label: semanticLabel,
          hint: hint,
          expanded: expanded,
          child: RawTextField(
            controller: controller,
            focusNode: focusNode,
            style: glossFieldBaseStyle(theme).merge(words),
            cursorColor: c.jadeText,
            cursorWidth: 2,
            cursorRadius: const Radius.circular(1),
            obscureText: obscureText,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            autofillHints: autofillHints,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            onEditingComplete: onEditingComplete,
            enabled: enabled,
            readOnly: readOnly,
            autofocus: autofocus,
            selectionColor: c.jadeTop.withValues(alpha: 0.32),
            keyboardAppearance: c.brightness,
            contextMenuBuilder: GlossTextSelectionMenu.editable,
            selectionControls: GlossTextSelectionControls.forPlatform(
              defaultTargetPlatform,
            ),
            magnifierConfiguration: GlossTextMagnifier.configuration,
          ),
        ),
      ),
    );
  }
}

/// A field of one line: [leading], the text and [trailing]. A tap anywhere puts
/// the caret in the text.
class GlossEntryWell extends StatelessWidget {
  /// A field around [child].
  const GlossEntryWell({
    super.key,
    required this.decoration,
    this.styles = const RawStyleOf([], {}),
    required this.child,
    this.focusNode,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.height,
  });

  /// The background.
  final GlossSurfaceDecoration decoration;

  /// Resolved field styles.
  final RawStyleOf styles;

  /// The text ([GlossEntryText]).
  final Widget child;

  /// The focus node that a tap focuses.
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// An icon before the text.
  final Widget? leading;

  /// A button or a unit after the text.
  final Widget? trailing;

  /// The height; a control's when null.
  final double? height;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled ? focusNode?.requestFocus : null,
        child: SizedBox(
          height: glossBodySize(
            styles,
            Size(0, height ?? glossGrownHeight(context, theme.controlHeight)),
          ).height,
          width: styles.fixedSize?.width.isFinite == true
              ? styles.fixedSize!.width
              : null,
          child: GlossGlazePointerSurface(
            enabled: enabled,
            decoration: decoration,
            child: Row(
              children: [
                if (leading != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: GlossSpacing.medium,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: styles.iconSize ?? 20,
                        color: enabled ? c.textSecondary : c.textDisabled,
                      ),
                      child: leading!,
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding:
                        styles.padding(Directionality.of(context)) ??
                        EdgeInsetsDirectional.only(
                          start: leading == null
                              ? GlossSpacing.regular
                              : GlossSpacing.small,
                          end: trailing == null
                              ? GlossSpacing.regular
                              : GlossSpacing.tight,
                        ),
                    child: child,
                  ),
                ),
                if (trailing != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: GlossSpacing.tight,
                    ),
                    child: trailing,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
