import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'text_field.dart';

/// A small box with a word: what something is filed under, a filter that is on
/// or off, one of several things put in.
///
/// With an [onSelected] a press turns it on and off; with an [onRemoved] it has
/// a cross at its end.
///
/// ```dart
/// SpectrumTag(
///   label: const Text('Print'),
///   selected: printed,
///   onSelected: (on) => setState(() => printed = on),
/// )
/// ```
///
/// Put several in a [SpectrumTagGroup].
///
/// {@category Inputs}
class SpectrumTag extends StatelessWidget {
  /// A tag that reads [label].
  const SpectrumTag({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onSelected,
    this.onPressed,
    this.onRemoved,
    this.removeLabel,
    this.emphasized = false,
    this.size,
    this.enabled = true,
    this.focusNode,
    this.statesController,
    this.style,
  }) : assert(
         onSelected == null || onPressed == null,
         'a press chooses the tag or acts, not both',
       );

  /// Its word.
  final Widget label;

  /// An icon or a small avatar before it.
  final Widget? icon;

  /// Whether it is on.
  final bool selected;

  /// Called with whether it is to be on.
  final ValueChanged<bool>? onSelected;

  /// Called on a press, for a tag that acts.
  final VoidCallback? onPressed;

  /// Called by the cross; no cross when null.
  final VoidCallback? onRemoved;

  /// What a screen reader calls the cross; "Delete" and the word when null.
  final String? removeLabel;

  /// Whether it is in the accent while it is on.
  final bool emphasized;

  /// How large it is; its form's size when null, and medium outside one.
  final SpectrumSize? size;

  /// Whether it can be used.
  final bool enabled;

  /// Its focus where it is pressed; its own when null.
  final FocusNode? focusNode;

  /// Its states where it is pressed, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [SpectrumThemeData.tagStyle]: the box, the words, the icon,
  /// the corner and the padding.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    if (onRemoved == null) return _tag(context, null);
    return IntrinsicWidth(
      child: RawListRow(
        control: spectrumTagCross(
          semanticLabel:
              removeLabel ??
              [
                RawWidgetsLocalizations.of(context).deleteButtonTooltip,
                ?switch (label) {
                  Text(:final data?) => data,
                  Text(:final textSpan?) => textSpan.toPlainText(),
                  _ => null,
                },
              ].join(' '),
          onPressed: enabled ? onRemoved : null,
          size: _size(context),
          style: selected && enabled
              ? SpectrumStyle(
                  iconColor: WidgetStatePropertyAll(
                    _ink(SpectrumPart(context, _layers(context), _still)),
                  ),
                )
              : null,
        ),
        builder: _tag,
      ),
    );
  }

  Set<WidgetState> get _still => {if (selected) WidgetState.selected};

  SpectrumSize _size(BuildContext context) =>
      SpectrumFormScope.sizeOf(context, size);

  List<SpectrumStyle?> _layers(BuildContext context) => [
    style,
    SpectrumTheme.of(context).tagStyle,
  ];

  Color _ink(SpectrumPart part) => part.ink(
    part.isDisabled
        ? part.colors.disabled
        : selected
        ? emphasized
              ? const Color(0xFFFFFFFF)
              : part.colors.gray[25]
        : part.inkOwn,
  );

  // [room]: the place of the cross.
  Widget _tag(BuildContext context, Widget? room) {
    final change = onSelected;
    final press =
        onPressed ?? (change == null ? null : () => change(!selected));
    if (press == null) {
      return MergeSemantics(
        child: _Hovered(
          builder: (context, over) => _face(context, {
            ..._still,
            if (!enabled) WidgetState.disabled,
            if (over && enabled) WidgetState.hovered,
          }, room),
        ),
      );
    }
    return RawButton(
      onPressed: enabled ? press : null,
      selected: selected,
      semanticSelected: change == null ? null : selected,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: SpectrumPart.cursor(_layers(context), enabled: enabled),
      builder: (context, states, _) =>
          SpectrumPressable(child: _face(context, states, room)),
    );
  }

  Widget _face(BuildContext context, Set<WidgetState> states, Widget? room) {
    final part = SpectrumPart(
      context,
      _layers(context),
      states,
      size: _size(context),
    );
    final c = part.colors;
    final ink = _ink(part);
    final sign = icon;
    final (rest, active) = !selected
        ? (c.gray[100], c.gray[200])
        : emphasized
        ? c.strongFill(c.accent)
        : (c.body, c.heading);
    return part.surface(
      SpectrumFace(
        fill: part.isDisabled
            ? c.disabledFill
            : part.isActive
            ? active
            : rest,
        radius: part.radius,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: part.look.minimumSize?.width ?? part.height,
          minHeight: part.look.minimumSize?.height ?? part.heightOf(context),
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsetsDirectional.only(
              start: sign == null ? part.edge : part.edge - part.iconInset,
              end: room == null ? part.edge : 0,
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: SpectrumWords(
              style: part.text(part.words, ink),
              icon: part.iconInk(ink),
              iconSize: part.look.iconSize ?? part.line,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: part.gap,
                children: [
                  ?sign,
                  Flexible(child: label),
                  ?room,
                ],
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
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has('onSelected', onSelected),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRemoved', onRemoved))
      ..add(StringProperty('removeLabel', removeLabel, defaultValue: null))
      ..add(FlagProperty('emphasized', value: emphasized, ifTrue: 'emphasized'))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(FlagProperty('enabled', value: enabled, ifTrue: 'enabled'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// Tells [builder] whether a pointer is over it.
class _Hovered extends StatefulWidget {
  const _Hovered({required this.builder});

  final Widget Function(BuildContext context, bool over) builder;

  @override
  State<_Hovered> createState() => _HoveredState();
}

class _HoveredState extends State<_Hovered> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: widget.builder(context, _over),
  );
}

/// Several [SpectrumTag]s that belong together, in as many rows as they need.
///
/// ```dart
/// SpectrumTagGroup(
///   labelText: 'Kinds',
///   children: [
///     for (final kind in kinds)
///       SpectrumTag(label: Text(kind), onRemoved: () => remove(kind)),
///   ],
/// )
/// ```
///
/// {@category Inputs}
class SpectrumTagGroup extends StatelessWidget {
  /// The tags [children].
  const SpectrumTagGroup({
    super.key,
    required this.children,
    this.labelText,
    this.helperText,
    this.errorText,
    this.action,
    this.emptyText,
    this.size,
  });

  /// The tags.
  final List<Widget> children;

  /// Their name.
  final String? labelText;

  /// A line of help under them.
  final String? helperText;

  /// What is wrong, in place of [helperText].
  final String? errorText;

  /// What stands after the last tag: a quiet button that clears them all.
  final Widget? action;

  /// Words in their place while there are none.
  final String? emptyText;

  /// How large the words round them are; the form's size when null, and medium
  /// outside one.
  final SpectrumSize? size;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final part = SpectrumPart(context, const [], const {}, size: own);
    final none = emptyText;
    return spectrumField(
      size: own,
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      fills: false,
      mergeSemantics: false,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: labelText == null ? 0 : 4),
        child: children.isEmpty && none != null
            ? Text(none, style: part.words.copyWith(color: part.colors.body))
            : RawWrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [...children, ?action],
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(StringProperty('emptyText', emptyText, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null));
  }
}
