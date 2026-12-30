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
import 'common.dart';
import 'entries.dart' show StreamlineFieldButton;
import 'in_field.dart';
import 'menus.dart' show ListKey;

/// The space between fields set one under another in a form.
///
/// A field's label sits close over its own window, and this keeps the field
/// above twice as far from it, by the painted letters: each label reads with
/// the field it names.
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

/// The room after a key at a window's end, the same in every field: an
/// [error]'s jewel stands clear of it.
double windowKeyEnd({required bool error}) =>
    error ? Metal.windowJewelRoom + 6 : 8;

/// [windowKeyEnd] after a [StreamlineFieldButton], whose key stands 3 within
/// the edge of what a finger reaches.
double fieldKeyEnd({required bool error}) => windowKeyEnd(error: error) - 3;

/// Says to the line typed in whether the list under it is [open]: a screen
/// reader hears it there, as it hears a select's on its button.
class FieldList extends InheritedWidget {
  /// Round a combobox's line.
  const FieldList({super.key, required this.open, required super.child});

  /// Whether the list shows.
  final bool open;

  /// [line], saying whether its list shows when it has one.
  static Widget say(BuildContext context, Widget line) {
    final list = context.dependOnInheritedWidgetOfExactType<FieldList>();
    return list == null ? line : Semantics(expanded: list.open, child: line);
  }

  @override
  bool updateShouldNotify(FieldList old) => old.open != open;
}

/// A field's frame: its label engraved above, the window, and its help or
/// error below.
///
/// The frame is ui_core's [RawInputDecorator]: the control in the window is
/// named by [label] and carries [errorText] or [helperText] as its hint
/// (invalid while in error), as a screen reader and the web read it; the
/// frame draws the words.
class FieldFrame extends StatelessWidget {
  /// A frame of [window] under [label], over [errorText] or [helperText].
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

  /// The words above the window, engraved in capitals where the language
  /// has them.
  final String? label;

  /// The window round the field's own content.
  final Widget window;

  /// The message below, when there is no [errorText].
  final String? helperText;

  /// The error below, in the error ink with its mark; the window lights its
  /// red jewel.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The control's focus: a tap on the label requests it.
  final FocusNode? focusNode;

  /// The pointer over the label, the control's own: a text cursor over a
  /// text field's.
  final MouseCursor labelCursor;

  /// Whether [window] is a group of controls with names of their own (a
  /// fieldset): its legend names the group, and the group keeps its width.
  final bool group;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The label, engraved: ui_core's own (a screen reader skips it, a tap on
  /// it focuses the control), or the same in capitals.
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

/// A control that is not a text field under a label, set as a text field's
/// is: [label] engraved above it, and [errorText] or [helperText] below. For
/// a segmented control, a group of chips, a picker or a control of your own.
///
/// A screen reader hears [label] as the control's name. When the [child] is
/// a [group] of controls with names of their own, such as chips, [label]
/// names the group instead and each keeps its own name.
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
/// {@category Text and value input}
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

  /// The words above the control, engraved in capitals where the language
  /// has them.
  final String label;

  /// The control.
  final Widget child;

  /// A message below, when there is no [errorText].
  final String? helperText;

  /// An error below, in the error ink with its mark.
  final String? errorText;

  /// Whether the control takes input: the label and message dim with it.
  final bool enabled;

  /// Whether [child] is a group of controls with names of their own.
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

/// A Streamline text field: a window of glass over a printed dial, set in a
/// chrome bezel on the page or in a seat on a card. Focus lights the dial
/// from below with the warm lamp; an error lights a red jewel at the
/// window's end and prints the message in the error ink. Its label is
/// engraved above it.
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
  /// A field editing [controller]'s text.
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

  /// The words above the window.
  final String? label;

  /// Printed on the dial while the field is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// Whether its text can be selected but not changed.
  final bool readOnly;

  /// Whether its text is hidden, for passwords.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action key.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises.
  final TextCapitalization textCapitalization;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the action key is pressed, before [onSubmitted]; given, the
  /// field keeps the focus.
  final VoidCallback? onEditingComplete;

  /// Called when the action key is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The most lines it shows; null grows without end.
  final int? maxLines;

  /// The fewest lines it shows.
  final int? minLines;

  /// The most characters it takes.
  final int? maxLength;

  /// How the text could go on, whole, from its first letter: while the caret is
  /// at the end, what it adds stands after it, fainter. Tab takes it all, Alt
  /// (Ctrl on Windows) with the arrow key one word, Escape hides it; typing the
  /// same letters goes on with it. On a phone a small key beside it takes it.
  /// Null: none.
  final String? suggestion;

  /// Formatters run on every change.
  final List<TextInputFormatter>? inputFormatters;

  /// What an autofill service may put in it.
  final Iterable<String> autofillHints;

  /// A widget before the text, such as an icon.
  final Widget? leading;

  /// A widget after the text, such as an icon button.
  final Widget? trailing;

  /// What a screen reader calls it; [label] when null, [hintText] when that is
  /// null too.
  final String? semanticLabel;

  /// The menu shown for a selection.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// Its style over [StreamlineThemeData.textFieldStyle]: `backgroundColor`
  /// (its dial), `foregroundColor` and `textStyle` (its words), `borderRadius`,
  /// `minimumSize` (its height), and its own light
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
