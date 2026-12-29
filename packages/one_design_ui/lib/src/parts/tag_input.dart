import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'select.dart';
import 'well.dart';

/// A field that holds several choices as tags, found by typing.
///
/// Backspace in the empty field takes the last tag away; the arrow keys go
/// back into the tags.
///
/// ```dart
/// OneTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class OneTagInput<T extends Object> extends StatefulWidget {
  /// A field that holds [values].
  const OneTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.displayStringForOption = _words,
    this.onCreate,
    this.maxTags,
    this.separators = const [','],
    this.controller,
    this.focusNode,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.style,
    this.tagStyle,
    this.menuStyle,
  });

  /// What it holds.
  final List<T> values;

  /// Called with what it holds as a tag comes or goes.
  final ValueChanged<List<T>> onChanged;

  /// What typing suggests.
  final Iterable<T> options;

  /// The words of a choice; typing is matched with them.
  final String Function(T value) displayStringForOption;

  /// Makes a choice of what was typed, or null to refuse it; without it only
  /// [options] can be taken.
  final T? Function(String text)? onCreate;

  /// The most tags it takes; null: any number.
  final int? maxTags;

  /// The letters that end a tag, besides Enter.
  final List<String> separators;

  /// Its text; its own when null.
  final TextEditingController? controller;

  /// Its focus; its own when null.
  final FocusNode? focusNode;

  /// Its name, over it.
  final String? labelText;

  /// Words in the empty field.
  final String? hintText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Its look over [OneThemeData.textFieldStyle]: the feel, the
  /// face, the words, the corner and the padding.
  final OneStyle? style;

  /// The tags' look over [OneThemeData.chipStyle]: the faces and the words.
  final OneStyle? tagStyle;

  /// The list's look over [OneThemeData.menuStyle].
  final OneStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<OneTagInput<T>> createState() => _OneTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

class _OneTagInputState<T extends Object> extends State<OneTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'OneTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final enabled = widget.enabled;
    final isTouch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    // A finger needs more height than a line of words has.
    final room = isTouch
        ? math.max(0.0, (44 - oneLineHeight(context, theme.textTheme.body)) / 2)
        : 0.0;
    return oneField(
      isTyped: true,
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: enabled,
      focusNode: _focus,
      child: IgnorePointer(
        ignoring: !enabled,
        child: RawTagInput<T>(
          values: widget.values,
          onChanged: widget.onChanged,
          options: widget.options,
          displayStringForOption: widget.displayStringForOption,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => OneEntry(
            controller: field.controller,
            focusNode: field.focusNode,
            layers: layers,
            hintText: widget.values.isEmpty ? widget.hintText : null,
            enabled: enabled,
            padding: EdgeInsets.symmetric(vertical: room),
            onSubmitted: (_) => field.submit(),
          ),
          tagBuilder: (context, value, tag) => _tag(
            context,
            widget.displayStringForOption(value),
            focused: tag.focused,
            onDeleted: tag.onDeleted,
          ),
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          optionBuilder: (context, option, states) => OneMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            style: widget.menuStyle,
          ),
          surfaceBuilder: (context, list) => OneClearOfWords(
            side: RawCombobox.sideOf(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: OneMenuPanel(
                style: widget.menuStyle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: list,
                ),
              ),
            ),
          ),
          layoutBuilder: (context, tags, field) => OneWell(
            layers: layers,
            enabled: enabled,
            isError: widget.errorText != null,
            onTap: _focus.requestFocus,
            padding: EdgeInsets.symmetric(
              vertical: isTouch
                  ? 0
                  : tags.isEmpty
                  ? 3
                  : 6,
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: isTouch ? 0 : 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final tag in tags)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: isTouch ? 4 : 0),
                    child: tag,
                  ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    // The hint has the whole line while there is no tag.
                    minWidth: tags.isEmpty ? double.infinity : 96,
                    minHeight: isTouch ? 44 : 28,
                  ),
                  child: IntrinsicWidth(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: 1,
                      heightFactor: 1,
                      child: field,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(
    BuildContext context,
    String words, {
    required bool focused,
    required VoidCallback onDeleted,
  }) {
    final part = OnePart(
      context,
      [
        for (final layer in [widget.tagStyle, OneTheme.of(context).chipStyle])
          oneItemStyle(layer),
      ],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final c = part.colors;
    return part.surface(
      OneFace(
        fill: c.isDark ? c.chosen : c.card,
        radius: 11,
        smooth: OneFace.running,
      ),
      washes: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12, end: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  words,
                  style: part.text(
                    part.theme.textTheme.secondary,
                    part.ink(c.ink),
                  ),
                ),
              ),
            ),
            // A screen reader takes a tag away with the tag's own action.
            MouseRegion(
              cursor: widget.enabled
                  ? SystemMouseCursors.click
                  : MouseCursor.defer,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: widget.enabled ? onDeleted : null,
                child: SizedBox.square(
                  dimension: 28,
                  child: Center(
                    child: OneIcon(
                      OneIcons.close,
                      size: 14,
                      applyTextScaling: false,
                      color: part.iconInk(c.inkMuted),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
