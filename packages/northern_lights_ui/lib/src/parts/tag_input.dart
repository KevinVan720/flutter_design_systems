import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../light/surface.dart';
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
/// AuroraTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class AuroraTagInput<T extends Object> extends StatefulWidget {
  /// A field that holds [values].
  const AuroraTagInput({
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

  /// The label above it.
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

  /// Its look over [AuroraThemeData.textFieldStyle]: the light under the
  /// caret, the face, the words, the corner and the padding.
  final AuroraStyle? style;

  /// The tags' look over [AuroraThemeData.chipStyle]: the faces and the words.
  final AuroraStyle? tagStyle;

  /// The list's look over [AuroraThemeData.menuStyle].
  final AuroraStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<AuroraTagInput<T>> createState() => _AuroraTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _AuroraTagInputState<T extends Object> extends State<AuroraTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'AuroraTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final enabled = widget.enabled;
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    // Under a finger the line that is typed takes a press as high as the field,
    // and the tags keep their distance from the edge by themselves.
    final room = touch ? 1.0 : 6.0;
    return auroraField(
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
          search: widget.search,
          debounceDuration: widget.debounceDuration,
          loadingBuilder: auroraOptionsLoading,
          errorBuilder: (context, error) =>
              auroraOptionsFailed(context, error, style: widget.menuStyle),
          displayStringForOption: widget.displayStringForOption,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => AuroraEntry(
            controller: field.controller,
            focusNode: field.focusNode,
            layers: layers,
            hintText: widget.values.isEmpty ? widget.hintText : null,
            enabled: enabled,
            minSize: Size(96, touch ? 44 : 28),
            onSubmitted: (_) => field.submit(),
          ),
          tagBuilder: (context, value, tag) => _tag(
            context,
            widget.displayStringForOption(value),
            focused: tag.focused,
            onDeleted: tag.onDeleted,
          ),
          optionBuilder: (context, option, states) => AuroraMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            style: widget.menuStyle,
          ),
          surfaceBuilder: (context, list) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: AuroraMenuPanel(
              style: widget.menuStyle,
              child: Padding(padding: const EdgeInsets.all(5), child: list),
            ),
          ),
          layoutBuilder: (context, tags, field) => AuroraWell(
            layers: layers,
            enabled: enabled,
            isError: widget.errorText != null,
            onTap: _focus.requestFocus,
            padding: EdgeInsetsDirectional.fromSTEB(
              tags.isEmpty ? 14 : 7,
              room,
              14,
              room,
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: touch ? 0 : 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final tag in tags)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: touch ? 5 : 0),
                    child: tag,
                  ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    // The hint of an empty field has the whole line.
                    minWidth: tags.isEmpty ? double.infinity : 0,
                  ),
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
    final part = AuroraPart(
      context,
      [
        for (final layer in [
          widget.tagStyle,
          AuroraTheme.of(context).chipStyle,
        ])
          auroraItemStyle(layer),
      ],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final c = part.colors;
    return AuroraSurface(
      states: part.states,
      effects: part.effects,
      face: part.face(
        AuroraFace(
          fill: focused ? c.chosenOver : c.raised,
          radius: 9,
          line: focused ? 1 : 0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 10, end: 2),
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
                    child: AuroraIcon(
                      AuroraIcons.close,
                      size: 13,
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
