import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Where a field's name stands.
///
/// {@category Inputs}
enum SpectrumLabelPosition {
  /// Over the field.
  top,

  /// Before it, on the line of its text.
  side,
}

/// Fields that belong together, one under another: it gives those in it one
/// size and one place for their names, and turns them off together.
///
/// ```dart
/// SpectrumForm(
///   labelPosition: SpectrumLabelPosition.side,
///   labelWidth: 120,
///   children: [
///     SpectrumTextField(labelText: 'Name', controller: name),
///     SpectrumTextField(labelText: 'Client', controller: client),
///   ],
/// )
/// ```
///
/// It checks and saves what is in it as Flutter's [Form] does: give that a key
/// round it.
///
/// {@category Inputs}
class SpectrumForm extends StatelessWidget {
  /// A column of [children].
  const SpectrumForm({
    super.key,
    required this.children,
    this.size = SpectrumSize.m,
    this.labelPosition = SpectrumLabelPosition.top,
    this.labelWidth = 120,
    this.emphasized = false,
  });

  /// The fields, and what stands between them.
  final List<Widget> children;

  /// How large they are.
  final SpectrumSize size;

  /// Where their names stand.
  final SpectrumLabelPosition labelPosition;

  /// How wide the names are where they stand beside their fields.
  final double labelWidth;

  /// Whether check boxes, radios and switches that are on are in the accent.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {}, size: size);
    return SpectrumFormScope(
      size: size,
      labelPosition: labelPosition,
      labelWidth: labelWidth,
      emphasized: emphasized,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: part.px(switch (size) {
          SpectrumSize.xs || SpectrumSize.s => 20,
          SpectrumSize.m => 24,
          SpectrumSize.l => 32,
          SpectrumSize.xl => 40,
        }),
        children: children,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(
        EnumProperty<SpectrumLabelPosition>('labelPosition', labelPosition),
      );
  }
}

/// What a [SpectrumForm] tells the fields in it. Not exported.
class SpectrumFormScope extends InheritedWidget {
  /// Tells [child].
  const SpectrumFormScope({
    super.key,
    required this.size,
    required this.labelPosition,
    required this.labelWidth,
    required this.emphasized,
    required super.child,
  });

  /// How large the fields are.
  final SpectrumSize size;

  /// Where their names stand.
  final SpectrumLabelPosition labelPosition;

  /// How wide a name beside its field is.
  final double labelWidth;

  /// Whether what is on is in the accent.
  final bool emphasized;

  /// The form round [context], or null.
  static SpectrumFormScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpectrumFormScope>();

  /// [own], or the size of the form round [context], or medium.
  static SpectrumSize sizeOf(BuildContext context, SpectrumSize? own) =>
      own ?? maybeOf(context)?.size ?? SpectrumSize.m;

  /// [own], or what the form round [context] says.
  static bool emphasizedOf(BuildContext context, bool? own) =>
      own ?? maybeOf(context)?.emphasized ?? false;

  @override
  bool updateShouldNotify(SpectrumFormScope old) =>
      old.size != size ||
      old.labelPosition != labelPosition ||
      old.labelWidth != labelWidth ||
      old.emphasized != emphasized;
}

/// A control with its name over it, and a line of help or what is wrong under
/// it.
///
/// `SpectrumTextField` and `SpectrumPicker` bring their own; use this round
/// anything else. A control inside one with an [errorText] shows itself as
/// wrong.
///
/// {@category Inputs}
class SpectrumField extends StatelessWidget {
  /// [child] with its words.
  const SpectrumField({
    super.key,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.size,
    this.focusNode,
    this.mergeSemantics,
    required this.child,
  });

  /// Its name.
  final String? labelText;

  /// A line of help under it.
  final String? helperText;

  /// What is wrong, in place of [helperText]; an empty string marks the
  /// control without words.
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// Whether it can be used.
  final bool enabled;

  /// How large its words are; its form's size when null.
  final SpectrumSize? size;

  /// The control's focus: a tap on the name gives it.
  final FocusNode? focusNode;

  /// Whether the name, the control and the help are read as one; decided by
  /// the control when null.
  final bool? mergeSemantics;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => spectrumField(
    size: SpectrumFormScope.sizeOf(context, size),
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    mergeSemantics: mergeSemantics,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('required', value: required, ifTrue: 'required'));
  }
}

/// [child] with a field's words. With [showsLabel] off the name is only heard;
/// a [group] of check boxes or radios stands further from its words, and shows
/// a sign before what is wrong. One that [fills] is as wide as its place, where
/// a group is as wide as its choices. Not exported.
Widget spectrumField({
  required SpectrumSize size,
  String? labelText,
  String? helperText,
  String? errorText,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  bool showsLabel = true,
  bool group = false,
  bool fills = true,
  required Widget child,
}) => RawInputDecorator(
  labelText: labelText,
  helperText: helperText,
  errorText: errorText == '' ? null : errorText,
  isError: errorText == '',
  required: required,
  enabled: enabled,
  focusNode: focusNode,
  mergeSemantics: mergeSemantics,
  builder: (context, parts) => _frame(
    context,
    parts,
    size,
    showsLabel: showsLabel,
    group: group,
    fills: fills && !group,
  ),
  child: child,
);

Widget _frame(
  BuildContext context,
  RawInputDecoratorDetails parts,
  SpectrumSize size, {
  required bool showsLabel,
  required bool group,
  required bool fills,
}) {
  final part = SpectrumPart(context, const [], {
    if (!parts.enabled) WidgetState.disabled,
  }, size: size);
  final c = part.colors;
  final name = showsLabel ? parts.label : null;
  final error = parts.errorText;
  final helper = parts.helperText;
  final quiet = part.words.copyWith(
    color: parts.enabled ? c.subdued : c.disabled,
  );
  // The targets of a group's choices reach over their lines.
  final reach = group
      ? math.max(0, (RawTapTargets.of(context).sizeOn().height - part.line) / 2)
      : 0;
  final gap = math.max(
    0.0,
    (part.height - part.line) / (group ? 1 : 2) - reach,
  );
  final label = name == null
      ? null
      : DefaultTextStyle.merge(
          style: quiet,
          child: parts.required
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(child: name),
                    SpectrumRequiredMark(part: part, color: quiet.color!),
                  ],
                )
              : name,
        );
  final Widget? words;
  if (error != null) {
    final text = Text(error, style: quiet.copyWith(color: c.negative[900]));
    words = !group
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(part.line),
                child: OverflowBox(
                  fit: OverflowBoxFit.deferToChild,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: SpectrumIcon(
                    SpectrumIcons.alertTriangle,
                    size: part.px(switch (size) {
                      SpectrumSize.xs => 14,
                      SpectrumSize.s => 16,
                      SpectrumSize.m => 20,
                      SpectrumSize.l => 22,
                      SpectrumSize.xl => 26,
                    }),
                    color: c.negative[900],
                  ),
                ),
              ),
              SizedBox(width: part.gap),
              Flexible(child: text),
            ],
          );
  } else if (helper != null && !parts.isError) {
    words = Text(helper, style: quiet);
  } else {
    words = null;
  }
  final under = words == null
      ? null
      : Padding(
          padding: EdgeInsets.only(top: gap),
          child: ExcludeSemantics(child: words),
        );
  final form = SpectrumFormScope.maybeOf(context);
  if (label != null && form?.labelPosition == SpectrumLabelPosition.side) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: form!.labelWidth,
          child: Padding(
            padding: EdgeInsets.only(
              top: group ? 0 : (part.height - part.line) / 2,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: label,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: fills
                ? CrossAxisAlignment.stretch
                : CrossAxisAlignment.start,
            children: [parts.control, ?under],
          ),
        ),
      ],
    );
  }
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: fills
        ? CrossAxisAlignment.stretch
        : CrossAxisAlignment.start,
    children: [
      if (label != null)
        Padding(
          padding: EdgeInsets.only(bottom: gap),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            widthFactor: fills ? null : 1,
            child: label,
          ),
        ),
      parts.control,
      ?under,
    ],
  );
}

/// The star after the name of a field that has to be filled in. Not exported.
class SpectrumRequiredMark extends StatelessWidget {
  /// A star as large as [part]'s words ask for.
  const SpectrumRequiredMark({
    super.key,
    required this.part,
    required this.color,
  });

  /// The field.
  final SpectrumPart part;

  /// The star's colour.
  final Color color;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Padding(
      // As wide as a space.
      padding: EdgeInsetsDirectional.only(start: part.em * 0.23),
      child: SizedBox(
        height: MediaQuery.textScalerOf(context).scale(part.line),
        child: Center(
          widthFactor: 1,
          child: SpectrumMark(
            switch (part.size) {
              SpectrumSize.l => SpectrumMarks.asterisk200,
              SpectrumSize.xl => SpectrumMarks.asterisk300,
              _ => SpectrumMarks.asterisk100,
            },
            width: part.px(switch (part.size) {
              SpectrumSize.l || SpectrumSize.xl => 10,
              _ => 8,
            }),
            color: color,
          ),
        ),
      ),
    ),
  );
}

/// The box of a field: white with a grey edge, which turns black while the
/// field is typed in; with the keyboard's focus it has the ring too. Not
/// exported.
class SpectrumFieldBox extends StatefulWidget {
  /// A box round [child].
  const SpectrumFieldBox({
    super.key,
    required this.layers,
    required this.states,
    required this.size,
    this.isPill = false,
    this.isMultiline = false,
    this.padding,
    this.leading,
    this.trailing,
    required this.child,
  });

  /// Its styles, the first wins.
  final List<SpectrumStyle?> layers;

  /// Its states; [WidgetState.focused] while something in it has the focus.
  final Set<WidgetState> states;

  /// How large it is.
  final SpectrumSize size;

  /// Whether its ends are round, as a search field's.
  final bool isPill;

  /// Whether it holds several lines, and what is beside them stands at the
  /// first.
  final bool isMultiline;

  /// The room at its start and its end; as its height asks for when null.
  final EdgeInsetsDirectional? padding;

  /// What stands before the text.
  final Widget? leading;

  /// What stands after the text, and after the sign of what is wrong.
  final Widget? trailing;

  /// The text.
  final Widget child;

  @override
  State<SpectrumFieldBox> createState() => _SpectrumFieldBoxState();
}

class _SpectrumFieldBoxState extends State<SpectrumFieldBox> {
  late final RawFocusShown _ring;

  @override
  void initState() {
    super.initState();
    _ring = RawFocusShown((_) {
      if (mounted) setState(() {});
    });
    _aim(first: true);
  }

  bool get _focused =>
      widget.states.contains(WidgetState.focused) &&
      !widget.states.contains(WidgetState.disabled);

  bool _was = false;

  void _aim({bool first = false}) {
    if (_focused == _was) return;
    _was = _focused;
    if (first) {
      _ring.onFocusChange(_focused);
    } else {
      // Outside the build that brought the news.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ring.onFocusChange(_was);
      });
    }
  }

  @override
  void didUpdateWidget(SpectrumFieldBox old) {
    super.didUpdateWidget(old);
    _aim();
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(
      context,
      widget.layers,
      widget.states,
      size: widget.size,
    );
    final c = part.colors;
    final hovered = part.isHovered;
    final line = part.isDisabled
        ? c.line
        : part.isError
        ? c.negative[_focused || hovered ? 1000 : 900]
        : _focused
        ? c.heading
        : hovered && c.line == c.gray[300]
        ? c.gray[400]
        : c.line;
    final edge = part.look.sideColor ?? line;
    final side = widget.isPill ? part.height / 2 : part.edge;
    final own = widget.padding;
    final room = part.look.padding(part.direction);
    final wrong = part.isError && !part.isDisabled;
    // What stands beside the first of several lines is as high as it.
    Widget beside(Widget child) => widget.isMultiline
        ? SizedBox(
            height:
                MediaQuery.textScalerOf(context).scale(part.line) +
                part.height -
                part.line,
            child: Center(widthFactor: 1, child: child),
          )
        : child;
    return SpectrumSurface(
      face: part.rimmed(
        SpectrumFace(
          fill: part.look.backgroundColor ?? c.gray[25],
          line: edge,
          lineWidth: 2,
          radius: widget.isPill ? part.corners.button : part.radius,
          corners: part.look.borderRadius?.resolve(part.direction),
          focus: _ring.value && _focused,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: part.look.minimumSize?.width ?? part.height,
          minHeight: part.look.minimumSize?.height ?? part.heightOf(context),
        ),
        child: Row(
          crossAxisAlignment: widget.isMultiline
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            SizedBox(width: room?.left ?? 2 + (own?.start ?? side)),
            if (widget.leading case final lead?) beside(lead),
            // Clear of the edge's lines, which are drawn over the box.
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: widget.isMultiline ? 2 : 0,
                ),
                child: widget.child,
              ),
            ),
            if (wrong)
              Padding(
                padding: EdgeInsetsDirectional.only(start: part.gap),
                child: Transform.translate(
                  offset: Offset(
                    part.direction == TextDirection.ltr
                        ? part.iconInset
                        : -part.iconInset,
                    0,
                  ),
                  child: beside(
                    SpectrumIcon(
                      SpectrumIcons.alertTriangle,
                      size: part.line,
                      color: c.negative[900],
                    ),
                  ),
                ),
              ),
            if (widget.trailing case final end?) beside(end),
            SizedBox(width: room?.right ?? 2 + (own?.end ?? side)),
          ],
        ),
      ),
    );
  }
}

/// A [SpectrumFieldBox] that finds out by itself whether a pointer is over it
/// and whether something in it has the focus: for a field of several entries.
/// Not exported.
class SpectrumFieldShell extends StatefulWidget {
  /// A box round [child].
  const SpectrumFieldShell({
    super.key,
    required this.layers,
    required this.size,
    this.enabled = true,
    this.isError = false,
    this.isMultiline = false,
    this.padding,
    this.leading,
    this.trailing,
    required this.child,
  });

  /// Its styles, the first wins.
  final List<SpectrumStyle?> layers;

  /// How large it is.
  final SpectrumSize size;

  /// Whether it can be used, and whether what is in it is wrong.
  final bool enabled, isError;

  /// Whether it holds several lines.
  final bool isMultiline;

  /// The room at its start and its end.
  final EdgeInsetsDirectional? padding;

  /// What stands before and after the entries.
  final Widget? leading, trailing;

  /// The entries.
  final Widget child;

  @override
  State<SpectrumFieldShell> createState() => _SpectrumFieldShellState();
}

class _SpectrumFieldShellState extends State<SpectrumFieldShell> {
  bool _over = false, _in = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: SpectrumFieldBox(
      layers: widget.layers,
      size: widget.size,
      isMultiline: widget.isMultiline,
      states: {
        if (!widget.enabled) WidgetState.disabled,
        if (_over && widget.enabled) WidgetState.hovered,
        if (_in) WidgetState.focused,
        if (widget.isError || RawInputDecorator.isErrorOf(context))
          WidgetState.error,
      },
      padding: widget.padding,
      leading: widget.leading,
      trailing: widget.trailing,
      // The entries', not a key's at its end.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (on) => setState(() => _in = on),
        child: widget.child,
      ),
    ),
  );
}

/// How the small grey keys at the end of a field stand: how wide each is, how
/// far from the next and from the field's end. Not exported.
({double box, double gap, double end}) spectrumFieldKeys(SpectrumPart part) =>
    switch (part.size) {
      SpectrumSize.xs || SpectrumSize.s => (box: part.px(16), gap: 8, end: 2),
      SpectrumSize.m => (box: part.px(20), gap: 4, end: 4),
      SpectrumSize.l => (box: part.px(24), gap: 8, end: 6),
      SpectrumSize.xl => (box: part.px(32), gap: 8, end: 6),
    };

/// A small grey key at the end of a field: a step up or down, an arrow, a
/// calendar. What takes its press is as high as the field and reaches to the
/// next. Not exported.
class SpectrumFieldKey extends StatelessWidget {
  /// A key that shows [sign].
  const SpectrumFieldKey({
    super.key,
    required this.sign,
    required this.states,
    required this.size,
  });

  /// What is on it.
  final Widget sign;

  /// Its states.
  final Set<WidgetState> states;

  /// How large its field is.
  final SpectrumSize size;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], states, size: size);
    final c = part.colors;
    final (:box, :gap, :end) = spectrumFieldKeys(part);
    final ink = part.isDisabled ? c.disabled : part.inkOwn;
    return SizedBox(
      width: box + math.min(gap / 2, end) * 2,
      height: part.height - 4,
      child: Center(
        child: SpectrumSink(
          pressed: part.isPressed,
          child: SpectrumSurface(
            face: SpectrumFace(
              fill: part.isDisabled ? c.disabledFill : part.step(c.gray, 100),
              radius: SpectrumCorners.at(part.corners.box, size),
              focus: part.isFocused,
            ),
            child: SizedBox.square(
              dimension: box,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: ink,
                    size: part.px(14),
                    applyTextScaling: false,
                  ),
                  child: sign,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The room between a field's end and its last [SpectrumFieldKey]. Not exported.
double spectrumFieldKeysEnd(SpectrumPart part) {
  final (box: _, :gap, :end) = spectrumFieldKeys(part);
  return end - math.min(gap / 2, end);
}

/// A plus, or a minus, for a [SpectrumFieldKey]. Not exported.
class SpectrumStepMark extends StatelessWidget {
  /// The mark for a field of [size].
  const SpectrumStepMark({super.key, required this.isPlus, required this.size});

  /// Whether it is a plus.
  final bool isPlus;

  /// How large the field is.
  final SpectrumSize size;

  @override
  Widget build(BuildContext context) {
    final (mark, width) = switch (size) {
      SpectrumSize.xs || SpectrumSize.s => (SpectrumMarks.dash75, 8.0),
      SpectrumSize.m => (SpectrumMarks.dash100, 10.0),
      SpectrumSize.l => (SpectrumMarks.dash200, 12.0),
      SpectrumSize.xl => (SpectrumMarks.dash300, 14.0),
    };
    final scale = SpectrumTheme.of(context).textTheme.scale.factor;
    final dash = SpectrumMark(
      mark,
      width: width * scale,
      color: IconTheme.of(context).color!,
    );
    if (!isPlus) return dash;
    return Stack(
      children: [
        dash,
        RotatedBox(quarterTurns: 1, child: dash),
      ],
    );
  }
}

/// The arrow of a field that opens a menu. Not exported.
class SpectrumOpenMark extends StatelessWidget {
  /// The arrow for a field of [size].
  const SpectrumOpenMark({super.key, required this.size});

  /// How large the field is.
  final SpectrumSize size;

  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: 1,
    child: SpectrumMark(
      switch (size) {
        SpectrumSize.xs || SpectrumSize.s => SpectrumMarks.chevron75,
        SpectrumSize.m => SpectrumMarks.chevron100,
        SpectrumSize.l => SpectrumMarks.chevron200,
        SpectrumSize.xl => SpectrumMarks.chevron300,
      },
      width:
          switch (size) {
            SpectrumSize.xl => 14.0,
            SpectrumSize.l => 12.0,
            _ => 10.0,
          } *
          SpectrumTheme.of(context).textTheme.scale.factor,
      color: IconTheme.of(context).color!,
    ),
  );
}
