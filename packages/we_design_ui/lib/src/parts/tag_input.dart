import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'option_views.dart';
import 'select.dart';
import 'well.dart';

/// A field that holds several choices as tags, found by typing.
///
/// Backspace in the empty field takes the last tag away; the arrow keys go
/// back into the tags.
///
/// ```dart
/// WeTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class WeTagInput<T extends Object> extends StatefulWidget {
  /// A field that holds [values].
  const WeTagInput({
    super.key,
    required this.values,
    required this.onChanged,
    this.options = const [],
    this.search,
    this.debounceDuration,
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

  /// Finds the suggestions for what is typed, in place of matching [options]. The
  /// list says that they are on their way, or that they did not come.
  final FutureOr<Iterable<T>> Function(String query)? search;

  /// How long typing has to rest before [search] runs; at every letter when
  /// null.
  final Duration? debounceDuration;

  /// The words of a choice; typing is matched with them.
  final String Function(T value) displayStringForOption;

  /// Makes a choice of what was typed, or null to refuse it; without it only
  /// [options] can be taken.
  final T? Function(String text)? onCreate;

  /// The most tags it takes; null: any number.
  final int? maxTags;

  /// The letters that end a tag, besides Enter.
  final List<String> separators;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its name, before what is in it.
  final String? labelText;

  /// Shown while it is empty.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, shown instead of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// Its look over [WeThemeData.textFieldStyle]: the ground,
  /// its edge, the words, the corner and the padding.
  final WeStyle? style;

  /// The tags' look over [WeThemeData.chipStyle]: the grounds and the words.
  final WeStyle? tagStyle;

  /// The list's look over [WeThemeData.menuStyle].
  final WeStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<WeTagInput<T>> createState() => _WeTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _WeTagInputState<T extends Object> extends State<WeTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'WeTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final enabled = widget.enabled;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    // Under a finger the line that is typed takes a press as high as the field,
    // and the tags keep their distance from the edge by themselves.
    final room = touch ? 6.0 : 14.0;
    final row = touch ? 44.0 : 28.0;
    return weField(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.required,
      enabled: enabled,
      focusNode: _focus,
      inside: true,
      child: IgnorePointer(
        ignoring: !enabled,
        child: RawTagInput<T>(
          values: widget.values,
          onChanged: widget.onChanged,
          options: widget.options,
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: weOptionsLoading,
          errorBuilder: (context, error) =>
              weOptionsFailed(context, error, style: widget.menuStyle),
          displayStringForOption: widget.displayStringForOption,
          onCreate: widget.onCreate,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => ListenableBuilder(
            listenable: _focus,
            builder: (context, _) => WeEntry(
              controller: field.controller,
              focusNode: field.focusNode,
              layers: layers,
              hintText: widget.values.isEmpty ? widget.hintText : null,
              enabled: enabled,
              // Behind tags it needs no line of its own until it is written in.
              minSize: Size(
                widget.values.isEmpty || _focus.hasFocus ? 96 : row,
                row,
              ),
              onSubmitted: (_) => field.submit(),
            ),
          ),
          tagBuilder: (context, value, tag) => _tag(
            context,
            widget.displayStringForOption(value),
            focused: tag.focused,
            onDeleted: tag.onDeleted,
          ),
          optionBuilder: (context, option, states) => WeMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            lined: true,
            style: widget.menuStyle,
          ),
          surfaceBuilder: (context, list) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: weOptions(list, style: widget.menuStyle),
          ),
          layoutBuilder: (context, tags, field) => WeWell(
            layers: layers,
            enabled: enabled,
            isError: widget.errorText != null,
            onTap: _focus.requestFocus,
            firstRow: row,
            padding: EdgeInsets.symmetric(horizontal: weSide, vertical: room),
            child: Wrap(
              spacing: 6,
              runSpacing: touch ? 0 : 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final tag in tags)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: touch ? 8 : 0),
                    child: tag,
                  ),
                // Alone it has the whole line for its hint.
                SizedBox(
                  width: widget.values.isEmpty ? double.infinity : null,
                  child: IntrinsicWidth(child: field),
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
    final part = WePart(
      context,
      [
        for (final layer in [widget.tagStyle, WeTheme.of(context).chipStyle])
          weItemStyle(layer),
      ],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final c = part.colors;
    return WeSurface(
      face: part.face(
        WeFace(fill: c.fill, radius: part.corners.tag, focus: focused),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  words,
                  style: part.text(part.type.secondary, part.ink(c.ink)),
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
                  // Room for the cross, which grows with the words.
                  dimension: math.max(
                    28,
                    MediaQuery.textScalerOf(context).scale(16) + 8,
                  ),
                  child: Center(
                    child: WeIcon(
                      WeIcons.close,
                      size: 14,
                      color: part.iconInk(c.inkFaint),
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
