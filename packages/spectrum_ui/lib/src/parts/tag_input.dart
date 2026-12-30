import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'menu.dart';
import 'option_views.dart';
import 'text_field.dart';

/// A field that holds several choices as tags, found by typing.
///
/// Backspace in the empty field takes the last tag away; the arrow keys go
/// back into the tags.
///
/// ```dart
/// SpectrumTagInput<String>(
///   labelText: 'Labels',
///   values: labels,
///   options: const ['Design', 'Research', 'Writing'],
///   onCreate: (words) => words,
///   onChanged: (next) => setState(() => labels = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumTagInput<T extends Object> extends StatefulWidget {
  /// A field that holds [values].
  const SpectrumTagInput({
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
    this.size,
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

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Its look over [SpectrumThemeData.textFieldStyle]: the face,
  /// its edge, the words, the corner and the padding.
  final SpectrumStyle? style;

  /// The tags' look over [SpectrumThemeData.tagStyle]: the faces and the words.
  final SpectrumStyle? tagStyle;

  /// The list's look over [SpectrumThemeData.menuStyle].
  final SpectrumStyle? menuStyle;

  static String _words(Object value) => value.toString();

  @override
  State<SpectrumTagInput<T>> createState() => _SpectrumTagInputState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('values', values))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

class _SpectrumTagInputState<T extends Object>
    extends State<SpectrumTagInput<T>> {
  FocusNode? _own;

  FocusNode get _focus =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'SpectrumTagInput'));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = SpectrumTheme.of(context);
    final layers = [widget.style, theme.textFieldStyle];
    final enabled = widget.enabled;
    final own = SpectrumFormScope.sizeOf(context, widget.size);
    final part = SpectrumPart(context, layers, const {}, size: own);
    final columns = const SpectrumMenuColumns();
    // The tags are a step smaller than the field, and keep as far from its
    // edge at its end as over them.
    final room = (part.height - 4 - part.px(24)) / 2;
    // A line of them is as high as what a finger needs for the words after them,
    // and the field no higher than another with it.
    final tall = math.max(
      part.px(24),
      math.min(32.0, RawTapTargets.of(context).sizeOn().height),
    );
    final air = (tall - part.px(24)) / 2;
    // The line that is typed, in a field as high as a text field.
    final line = math.max(
      tall,
      MediaQuery.textScalerOf(context).scale(part.line) +
          part.height -
          part.line -
          4 -
          2 * (room - air),
    );
    return spectrumField(
      size: own,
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
          loadingBuilder: spectrumOptionsLoading,
          errorBuilder: (context, error) =>
              spectrumOptionsFailed(context, error, style: widget.menuStyle),
          displayStringForOption: widget.displayStringForOption,
          highlightFollowsPointer: true,
          focusedByKeysOnly: true,
          onCreate: widget.onCreate,
          maxTags: widget.maxTags,
          separators: widget.separators,
          controller: widget.controller,
          focusNode: _focus,
          semanticLabel: widget.labelText,
          fieldBuilder: (context, field) => SpectrumEntry(
            controller: field.controller,
            focusNode: field.focusNode,
            layers: layers,
            size: own,
            hintText: widget.values.isEmpty ? widget.hintText : null,
            enabled: enabled,
            isHigh: false,
            onSubmitted: (_) => field.submit(),
          ),
          tagBuilder: (context, value, tag) => _tag(
            context,
            widget.displayStringForOption(value),
            focused: tag.focused,
            onDeleted: tag.onDeleted,
          ),
          optionBuilder: (context, option, states) => SpectrumMenuRow(
            label: Text(widget.displayStringForOption(option)),
            states: states,
            columns: columns,
            size: own,
            style: widget.menuStyle,
            isRingInside: true,
          ),
          surfaceBuilder: (context, list) =>
              SpectrumOptionsPiece(style: widget.menuStyle, child: list),
          layoutBuilder: (context, tags, field) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: enabled ? _focus.requestFocus : null,
            child: SpectrumFieldShell(
              layers: layers,
              size: own,
              enabled: enabled,
              isError: widget.errorText != null,
              isMultiline: true,
              padding: EdgeInsetsDirectional.only(
                start: tags.isEmpty ? part.edge : room,
                end: part.edge,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: room - air),
                child: RawWrap(
                  spacing: 4,
                  runSpacing: math.max(0, 4 - 2 * air),
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final tag in tags)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: air),
                        child: tag,
                      ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        // The hint of an empty field has the whole line.
                        minWidth: tags.isEmpty ? double.infinity : 72,
                      ),
                      child: SizedBox(
                        height: line,
                        child: IntrinsicWidth(child: field),
                      ),
                    ),
                  ],
                ),
              ),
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
    final part = SpectrumPart(
      context,
      [
        for (final layer in [
          widget.tagStyle,
          SpectrumTheme.of(context).tagStyle,
        ])
          spectrumItemStyle(layer),
      ],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
      size: SpectrumSize.s,
    );
    final c = part.colors;
    return SpectrumSurface(
      face: part.face(
        SpectrumFace(fill: c.gray[100], radius: part.radius, focus: focused),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: part.edge),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: (part.height - part.line) / 2,
                ),
                child: Text(
                  words,
                  style: part.text(part.words, part.ink(part.inkOwn)),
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
                  dimension: part.height,
                  child: Center(
                    child: SpectrumIcon(
                      SpectrumIcons.close,
                      size: part.px(14),
                      color: part.iconInk(c.subdued),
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
