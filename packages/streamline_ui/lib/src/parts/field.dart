import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/fonts.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'entries.dart' show StreamlineFieldButton;
import 'in_field.dart';
import 'menus.dart' show ListKey;

/// The space between the fields of a form. It is about twice the space between
/// a label and its own field, so that each label clearly belongs to the field
/// below it.
///
/// ```dart
/// Column(
///   crossAxisAlignment: CrossAxisAlignment.stretch,
///   spacing: streamlineFieldSpacing,
///   children: const [
///     StreamlineTextField(label: 'From'),
///     StreamlineTextField(label: 'To'),
///   ],
/// )
/// ```
///
/// {@category Inputs}
const double streamlineFieldSpacing = 14;

/// The space after a button at the end of a field, with space for the mark of
/// an [error].
double windowKeyEnd({required bool error}) =>
    error ? Metal.windowJewelRoom + 6 : 8;

/// [windowKeyEnd] after a [StreamlineFieldButton], which is drawn 3 smaller on
/// each side than its tap target.
double fieldKeyEnd({required bool error}) => windowKeyEnd(error: error) - 3;

/// The [windowKeyEnd] after a [button] with a surface, in a field that is
/// [high]: the same space as above it. A round button is inside the 48 pixels
/// that can be pressed.
double buttonEnd(Widget button, double high, {required bool error}) {
  final face = math.min(44.0, high - 16);
  return math.max(
    0,
    math.max(windowKeyEnd(error: error), (high - face) / 2) -
        (button is StreamlineIconButton ? (48 - face) / 2 : 0),
  );
}

/// Tells the text of a field whether the list below it is [open], for a screen
/// reader.
class FieldList extends InheritedWidget {
  /// Stands round the text of a combobox.
  const FieldList({super.key, required this.open, required super.child});

  /// Whether the list shows.
  final bool open;

  /// [line] with whether its list shows, when it has one.
  static Widget say(BuildContext context, Widget line) {
    final list = context.dependOnInheritedWidgetOfExactType<FieldList>();
    return list == null ? line : Semantics(expanded: list.open, child: line);
  }

  @override
  bool updateShouldNotify(FieldList old) => old.open != open;
}

/// A field with its label above it and its help or error text below.
///
/// It uses ui_core's [RawInputDecorator]: a screen reader reads [label] as the
/// name of the control in it, and [errorText] or [helperText] as its hint.
class FieldFrame extends StatelessWidget {
  /// Puts [window] under [label] and over [errorText] or [helperText].
  const FieldFrame({
    super.key,
    required this.label,
    required this.window,
    required this.helperText,
    required this.errorText,
    required this.enabled,
    this.focusNode,
    this.labelCursor = SystemMouseCursors.text,
    this.group = false,
    this.semanticLabel,
  });

  /// The label above it, in capitals.
  final String? label;

  /// The box of the field with its content.
  final Widget window;

  /// The message below, when there is no [errorText].
  final String? helperText;

  /// The error text below, shown instead of [helperText]. The field shows an
  /// error too.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The control's focus node. A press on the label gives it the focus.
  final FocusNode? focusNode;

  /// The mouse cursor over the label.
  final MouseCursor labelCursor;

  /// Whether [window] holds several controls with names of their own. [label]
  /// is then the name of the group.
  final bool group;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The label. A screen reader skips it, since the control has the same name,
  /// and a press on it gives the control the focus.
  Widget? _label(BuildContext context, Widget? given) {
    final words = label;
    if (given == null || words == null) return null;
    final theme = pageThemeOf(context);
    final shown = theme.textTheme.caps(
      words,
      Localizations.maybeLocaleOf(context),
    );
    final style = streamlineScriptStyle(theme.textTheme.overline, shown);
    if (shown == words && semanticLabel == null) {
      return DefaultTextStyle.merge(style: style, maxLines: 2, child: given);
    }
    Widget text = Text(shown, style: style, maxLines: 2);
    final node = focusNode;
    if (enabled && node != null) {
      text = MouseRegion(
        cursor: labelCursor,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: node.requestFocus,
          child: text,
        ),
      );
    }
    return ExcludeSemantics(child: text);
  }

  @override
  Widget build(BuildContext context) {
    // Its name and its note stand on the page, not on the window.
    final theme = pageThemeOf(context);
    final c = theme.colors;
    return RawInputDecorator(
      labelText: semanticLabel ?? label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      child: window,
      builder: (context, parts) {
        final error = parts.error;
        final message = error ?? parts.helper;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: group
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.stretch,
          children: [
            if (_label(context, parts.label) case final name?)
              Padding(
                // On the window's own edge, and half the ink-to-ink space
                // of [streamlineFieldSpacing] above it.
                padding: const EdgeInsets.only(bottom: 5),
                child: name,
              ),
            parts.control,
            if (message != null)
              Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (error != null) ...[
                      StreamlineIcon(
                        StreamlineIcons.error,
                        size: 17,
                        color: c.error,
                      ),
                      const Gap(6),
                    ],
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.small.copyWith(
                          color: error != null ? c.error : c.inkSoft,
                        ),
                        child: message,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Puts a [label] above a control that isn't a text field, and an [errorText]
/// or [helperText] below it, as a text field has them: for a segmented control,
/// chips, a picker or a control of your own.
///
/// A screen reader reads [label] as the control's name. When [child] is a
/// [group] of controls with names of their own, [label] is the name of the
/// group.
///
/// ```dart
/// StreamlineField(
///   label: 'Priority',
///   child: StreamlineSegmentedButton<int>(
///     value: priority,
///     options: const [
///       StreamlineToggleOption(value: 0, label: 'Low'),
///       StreamlineToggleOption(value: 1, label: 'High'),
///     ],
///     onChanged: (p) => setState(() => priority = p),
///   ),
/// )
/// ```
///
/// {@category Inputs}
class StreamlineField extends StatelessWidget {
  /// [child] under [label].
  const StreamlineField({
    super.key,
    required this.label,
    required this.child,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.group = false,
  });

  /// The label above the control, in capitals.
  final String label;

  /// The control.
  final Widget child;

  /// A message below, when there is no [errorText].
  final String? helperText;

  /// The error text below, shown instead of [helperText].
  final String? errorText;

  /// Whether the control can be used. When false, the label and the text below
  /// are fainter.
  final bool enabled;

  /// Whether [child] holds several controls with names of their own.
  final bool group;

  @override
  Widget build(BuildContext context) => FieldFrame(
    label: label,
    window: child,
    helperText: helperText,
    errorText: errorText,
    enabled: enabled,
    labelCursor: SystemMouseCursors.basic,
    group: group,
  );
}

/// A field for text, with its [label] above it. A light from below shows the
/// focus. An error lights a red mark at its end and shows [errorText].
///
/// ```dart
/// StreamlineTextField(
///   label: 'From',
///   hintText: 'City or station',
///   onChanged: (s) => from = s,
/// )
/// ```
///
/// {@category Inputs}
class StreamlineTextField extends StatelessWidget {
  /// A field that edits the text of [controller].
  const StreamlineTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.suggestion,
    this.inputFormatters,
    this.autofillHints = const <String>[],
    this.leading,
    this.trailing,
    this.semanticLabel,
    this.contextMenuBuilder = RawTextField.defaultContextMenuBuilder,
    this.style,
  });

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The label above it.
  final String? label;

  /// Printed on the dial while the field is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether the text is hidden, as for a password.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard to show; null suits the number of lines.
  final TextInputType? keyboardType;

  /// The action button of the keyboard.
  final TextInputAction? textInputAction;

  /// How the keyboard sets capitals.
  final TextCapitalization textCapitalization;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the action button of the keyboard is pressed, before
  /// [onSubmitted]. When given, the field keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Called when the action button of the keyboard is pressed, or Enter.
  final ValueChanged<String>? onSubmitted;

  /// The most lines it shows; null sets no limit.
  final int? maxLines;

  /// The least lines it shows.
  final int? minLines;

  /// The most characters it takes.
  final int? maxLength;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning. While the cursor is at the end, the rest stands after it,
  /// fainter. Tab takes it all, Alt (Ctrl on Windows) with the arrow key one
  /// word, and Escape hides it. On a phone a small button beside it takes it.
  /// Null suggests nothing.
  final String? suggestion;

  /// Formatters that change or limit what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// What the platform may fill in, as an address.
  final Iterable<String> autofillHints;

  /// A widget before the text, as an icon.
  final Widget? leading;

  /// A widget after the text, as a [StreamlineFieldButton].
  final Widget? trailing;

  /// The name for a screen reader. Null uses [label] or, without one,
  /// [hintText].
  final String? semanticLabel;

  /// Builds the menu for selected text.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its style, over [StreamlineThemeData.textFieldStyle]. Uses
  /// `backgroundColor` for the field, `foregroundColor`, `textStyle`,
  /// `borderRadius`, `minimumSize` for the height, and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).textFieldStyle],
    _build,
    ground: DressedGround.window,
  );

  Widget _build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([this.style, theme.textFieldStyle], const {});
    final style = theme.textTheme.body.copyWith(
      fontSize: look.textStyle?.fontSize ?? 16,
      color: c.ink,
    );
    final several = (maxLines ?? 2) > 1;
    return FieldFrame(
      label: label,
      helperText: helperText,
      errorText: errorText,
      enabled: enabled,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      window: RawTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: hintText,
        errorText: errorText,
        enabled: enabled,
        readOnly: readOnly,
        obscureText: obscureText,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        onChanged: onChanged,
        onEditingComplete: onEditingComplete,
        onSubmitted: onSubmitted,
        maxLines: maxLines,
        minLines: minLines,
        maxLength: maxLength,
        suggestion: suggestion,
        suggestionStyle: TextStyle(
          color: Color.lerp(c.inkSoft, c.dial, c.isLight ? 0.22 : 0.3),
        ),
        suggestionButtonBuilder: (context, take) => _TakeKey(take: take),
        inputFormatters: inputFormatters,
        autofillHints: autofillHints,
        style: style,
        cursorColor: c.accent,
        cursorErrorColor: c.error,
        selectionColor: c.lamp.withValues(alpha: 0.4),
        contextMenuBuilder: contextMenuBuilder,
        builder: (context, field) {
          final m = Metal.of(context);
          final seated = streamlineSeated(context, StreamlineTextField);
          final rtl = Directionality.of(context) == TextDirection.rtl;
          final error = field.states.contains(WidgetState.error);
          final shown = field.style ?? style;
          // A line is laid out on whole pixels.
          final line =
              (MediaQuery.textScalerOf(context).scale(shown.fontSize ?? 16) *
                      (shown.height ?? 1.35))
                  .roundToDouble();
          // As high as a field of one line.
          final height = math.max(
            heightOf(context, look, fieldHeight),
            line + 2 * airOf(theme),
          );
          // Over several lines, what stands at the start and the error jewel are on
          // the first, and the key at the end is on the last: each has the middle of
          // a field of one line.
          Widget beside(Widget child) => several
              ? ConstrainedBox(
                  constraints: BoxConstraints(minHeight: height),
                  child: Center(widthFactor: 1, heightFactor: 1, child: child),
                )
              : child;
          return MetalPart(
            states: field.states,
            paint: (cv, s, v) => m.window(
              cv,
              rr(Offset.zero & s, theme.shapes.field),
              v,
              seated,
              error: error,
              rtl: rtl,
              errorLine: several ? math.max(height, line) / 2 : null,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: 18,
                end: trailing is StreamlineFieldButton || trailing is ListKey
                    ? fieldKeyEnd(error: error)
                    : streamlineHasFace(trailing)
                    ? buttonEnd(trailing!, height, error: error)
                    : error
                    ? Metal.windowJewelRoom + 8
                    : 16,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: c.inkSoft, size: 20),
                child: Row(
                  crossAxisAlignment: several
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ConstrainedBox(
                        // A field of several lines starts at as many as
                        // [minLines] asks for: a composer of one line grows as it
                        // is written.
                        constraints: BoxConstraints(
                          minHeight: several && (minLines ?? 2) > 1
                              ? heightOf(context, look, 96)
                              : height,
                        ),
                        child: Row(
                          crossAxisAlignment: several
                              ? CrossAxisAlignment.start
                              : CrossAxisAlignment.center,
                          children: [
                            if (leading case final leading?) ...[
                              beside(AppContent.orWords(leading)),
                              const Gap(10),
                            ],
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: several
                                      ? math.max(0, (height - line) / 2)
                                      : airOf(theme),
                                ),
                                child: FieldList.say(
                                  context,
                                  RawCapCenter(
                                    child: RawTextFieldHint(
                                      field: field,
                                      // Suggested words stand where the hint
                                      // would.
                                      hint: Text(
                                        field.suggested == null
                                            ? field.hintText ?? ''
                                            : '',
                                        style: TextStyle(color: c.inkSoft),
                                        strutStyle: StrutStyle.fromTextStyle(
                                          field.style ?? style,
                                          forceStrutHeight: true,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (trailing case final trailing?) ...[
                      const Gap(8),
                      beside(
                        StreamlineInField(
                          most: height - 16,
                          child: AppContent.orWords(
                            trailing,
                            key:
                                trailing is StreamlineFieldButton ||
                                trailing is ListKey,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// What takes the suggested words, behind them: the Tab key's cap, or on a phone
// a small catalin key with an arrow.
class _TakeKey extends StatefulWidget {
  const _TakeKey({required this.take});

  final VoidCallback take;

  @override
  State<_TakeKey> createState() => _TakeKeyState();
}

class _TakeKeyState extends State<_TakeKey> {
  bool _down = false;

  void _press(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final touch = switch (RawPlatformScope.of(context)) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      _ => false,
    };
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: widget.take,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: SizedBox(
            // No taller than a line of the text.
            height: 21,
            width: touch ? 38 : null,
            child: MetalPart(
              states: {if (_down) WidgetState.pressed},
              paint: (c, s, v) => m.catalin(
                c,
                m.seat(c, rr(Offset.zero & s, m.corner(6))),
                m.neutral,
                v,
              ),
              travel: (v) => v.press,
              child: Center(
                widthFactor: touch ? null : 1,
                child: touch
                    ? KeyIcon(
                        size: 13,
                        most: 13,
                        color: m.colors.onNeutral,
                        child: m.theme.glyphs.build(context, RawGlyph.forward),
                      )
                    : MediaQuery.withNoTextScaling(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'Tab',
                            style: m.theme.textTheme.small.copyWith(
                              color: m.colors.onNeutral,
                              fontSize: 11,
                              height: 1.1,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
