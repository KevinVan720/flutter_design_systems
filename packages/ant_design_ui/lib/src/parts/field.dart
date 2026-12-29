import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../icons/marks.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Where a field's name stands on a computer. On a phone it stands over it.
///
/// {@category Inputs}
enum AntLabelPosition {
  /// Over the field.
  top,

  /// Before it, on the line of its text, with a colon after it.
  side,
}

/// How a field's box looks on a computer.
///
/// {@category Inputs}
enum AntFieldVariant {
  /// White with a line: the usual one.
  outlined,

  /// Grey without a line, until it is typed in.
  filled,

  /// Without a box: no ground, no line, no shadow and no room at its edge, not
  /// those of the theme's style either.
  borderless,

  /// With a line under it, and none round it.
  underlined,
}

/// Fields that belong together, one under another: it gives those in it one
/// size, one look and one place for their names.
///
/// On a phone they are the rows of a list, with a line between them.
///
/// ```dart
/// AntForm(
///   children: [
///     AntInput(labelText: 'Name', controller: name),
///     AntInput(labelText: 'Client', controller: client),
///   ],
/// )
/// ```
///
/// It checks and saves what is in it as Flutter's [Form] does: give that a key
/// round it.
///
/// {@category Inputs}
class AntForm extends StatelessWidget {
  /// A column of [children].
  const AntForm({
    super.key,
    required this.children,
    this.size = AntSize.middle,
    this.variant = AntFieldVariant.outlined,
    this.labelPosition = AntLabelPosition.top,
    this.labelWidth = 120,
  });

  /// The fields, and what stands between them.
  final List<Widget> children;

  /// How large they are.
  final AntSize size;

  /// How their boxes look.
  final AntFieldVariant variant;

  /// Where their names stand.
  final AntLabelPosition labelPosition;

  /// How wide the names are where they stand beside their fields.
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final theme = AntTheme.of(context);
    final c = theme.colors;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed)
          if (theme.isMobile && i > 0)
            // From where the names begin, as between the rows of a list.
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: 16),
                  child: AntHairline(),
                ),
                child,
              ],
            )
          else
            child,
      ],
    );
    return AntFormScope(
      size: size,
      variant: variant,
      labelPosition: labelPosition,
      labelWidth: labelWidth,
      child: theme.isMobile
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: c.container,
                border: Border.symmetric(
                  horizontal: BorderSide(color: c.border),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: column,
              ),
            )
          : column,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(EnumProperty<AntFieldVariant>('variant', variant))
      ..add(EnumProperty<AntLabelPosition>('labelPosition', labelPosition));
  }
}

/// What an [AntForm] tells the fields in it. Not exported.
class AntFormScope extends InheritedWidget {
  /// Tells [child].
  const AntFormScope({
    super.key,
    required this.size,
    required this.variant,
    required this.labelPosition,
    required this.labelWidth,
    required super.child,
  });

  /// How large the fields are.
  final AntSize size;

  /// How their boxes look.
  final AntFieldVariant variant;

  /// Where their names stand.
  final AntLabelPosition labelPosition;

  /// How wide a name beside its field is.
  final double labelWidth;

  /// The form round [context], or null.
  static AntFormScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntFormScope>();

  /// [own], or the size of the form round [context], or the middle one.
  static AntSize sizeOf(BuildContext context, AntSize? own) =>
      own ?? maybeOf(context)?.size ?? AntSize.middle;

  /// [own], or what the form round [context] says.
  static AntFieldVariant variantOf(
    BuildContext context,
    AntFieldVariant? own,
  ) => own ?? maybeOf(context)?.variant ?? AntFieldVariant.outlined;

  @override
  bool updateShouldNotify(AntFormScope old) =>
      old.size != size ||
      old.variant != variant ||
      old.labelPosition != labelPosition ||
      old.labelWidth != labelWidth;
}

/// A control with its name over it, and a line of help or what is wrong under
/// it.
///
/// [AntInput] and [AntSelect] bring their own; use this round anything else. A
/// control inside one with an [errorText] shows itself as wrong.
///
/// {@category Inputs}
class AntField extends StatelessWidget {
  /// [child] with its words.
  const AntField({
    super.key,
    this.labelText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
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

  /// The control's focus: a tap on the name gives it.
  final FocusNode? focusNode;

  /// Whether the name, the control and the help are read as one; decided by
  /// the control when null.
  final bool? mergeSemantics;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => antField(
    group: true,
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
/// a [group] of choices is as wide as they are, where a field is as wide as its
/// place. A field on a phone that is [bare] stands on what is there: a search
/// field has a box of its own. Not exported.
Widget antField({
  AntSize size = AntSize.middle,
  String? labelText,
  String? helperText,
  String? errorText,
  bool required = false,
  bool enabled = true,
  FocusNode? focusNode,
  bool? mergeSemantics,
  bool showsLabel = true,
  bool group = false,
  bool bare = false,
  bool arrow = false,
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
  builder: (context, parts) {
    final part = AntPart(context, const [], {
      if (!parts.enabled) WidgetState.disabled,
    }, size: size);
    final frame = part.isMobile ? _phoneFrame : _frame;
    return frame(
      part,
      parts,
      form: AntFormScope.maybeOf(context),
      name: showsLabel ? parts.label : null,
      group: group,
      bare: bare,
      arrow: arrow,
    );
  },
  child: child,
);

// The star of a field that has to be filled in.
Widget _star(AntPart part) => ExcludeSemantics(
  child: Text(
    '*',
    style: part.type.base.copyWith(color: part.colors.error.base, height: 1),
  ),
);

Widget _frame(
  AntPart part,
  RawInputDecoratorDetails parts, {
  required AntFormScope? form,
  required Widget? name,
  required bool group,
  required bool bare,
  required bool arrow,
}) {
  final c = part.colors;
  final type = part.type;
  final beside = form?.labelPosition == AntLabelPosition.side;
  final error = parts.errorText;
  final helper = parts.isError ? null : parts.helperText;
  final words = error ?? helper;
  Widget? under = words == null
      ? null
      : ExcludeSemantics(
          child: Text(
            words,
            style: type.base.copyWith(
              color: error == null ? c.textTertiary : c.error.base,
            ),
          ),
        );
  // In a form the help stands in the room between two fields.
  if (form != null || under != null) {
    under = ConstrainedBox(
      constraints: BoxConstraints(minHeight: part.metrics.lg),
      child: under,
    );
  }
  final label = name == null
      ? null
      : DefaultTextStyle.merge(
          style: type.base,
          child: !parts.required && !beside
              ? name
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    if (parts.required) _star(part),
                    Flexible(child: name),
                  ],
                ),
        );
  final control = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: group
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.stretch,
    children: [
      if (beside && group)
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: parts.control,
          ),
        )
      else
        parts.control,
      ?under,
    ],
  );
  if (label != null && beside) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: form!.labelWidth,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.height),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              heightFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: label),
                  ExcludeSemantics(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: 2,
                        end: 8,
                      ),
                      child: Text(':', style: type.base),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(child: control),
      ],
    );
  }
  if (label == null) return control;
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: group
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.only(bottom: part.metrics.xs),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1,
          widthFactor: group ? 1 : null,
          child: label,
        ),
      ),
      control,
    ],
  );
}

// A row of a phone's form: the name small over the entry, 12 above and below.
// One that stands alone brings the white ground of such a row.
Widget _phoneFrame(
  AntPart part,
  RawInputDecoratorDetails parts, {
  required AntFormScope? form,
  required Widget? name,
  required bool group,
  required bool bare,
  required bool arrow,
}) {
  final c = part.colors;
  final type = part.type;
  final error = parts.errorText;
  final words = error ?? (parts.isError ? null : parts.helperText);
  final inner = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: group
        ? CrossAxisAlignment.start
        : CrossAxisAlignment.stretch,
    children: [
      if (name != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: DefaultTextStyle.merge(
            style: type.base.copyWith(color: c.textSecondary, height: 1.5),
            child: parts.required
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      _star(part),
                      Flexible(child: name),
                    ],
                  )
                : name,
          ),
        ),
      parts.control,
      if (words != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: ExcludeSemantics(
            child: Text(
              words,
              style: type.small.copyWith(
                color: error == null ? c.textTertiary : c.error.base,
              ),
            ),
          ),
        ),
    ],
  );
  if (bare || group && form == null) return inner;
  final row = AntFieldGround(
    corners: form == null ? part.corners.lg : 0,
    child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        form == null ? 12 : 16,
        12,
        12,
        12,
      ),
      child: !arrow
          ? inner
          : Row(
              spacing: 4,
              children: [
                Expanded(child: inner),
                AntIcon(AntMarks.right, size: 19, color: c.textQuaternary),
              ],
            ),
    ),
  );
  return form != null
      ? row
      : AntSurface(
          face: AntFace(fill: c.container, radius: part.corners.lg),
          child: row,
        );
}

/// The ground of a phone's field, darker while a control that fills it is held.
/// Not exported.
class AntFieldGround extends StatefulWidget {
  /// The ground of [child].
  const AntFieldGround({super.key, required this.corners, required this.child});

  /// Its corners.
  final double corners;

  /// The field.
  final Widget child;

  /// Tells the ground round [context] whether its control is [held].
  static void press(BuildContext context, {required bool held}) =>
      context.findAncestorStateOfType<_AntFieldGroundState>()?._hold(held);

  @override
  State<AntFieldGround> createState() => _AntFieldGroundState();
}

class _AntFieldGroundState extends State<AntFieldGround> {
  bool _held = false;

  void _hold(bool held) {
    if (held != _held) setState(() => _held = held);
  }

  @override
  Widget build(BuildContext context) {
    final line = AntTheme.of(context).colors.border;
    return AntSurface(
      face: AntFace(
        fill: line.withValues(alpha: _held ? null : 0),
        radius: widget.corners,
      ),
      child: widget.child,
    );
  }
}

/// The box of a computer's field: its line turns blue under a pointer, and a
/// pale band comes round it while it is typed in. Not exported.
AntFace antFieldFace(
  AntPart part, {
  required AntFieldVariant variant,
  required bool active,
}) {
  final c = part.colors;
  final wrong = part.isError;
  final tone = wrong ? c.error : c.primary;
  final clear = c.container.withValues(alpha: 0);
  final underlined = variant == AntFieldVariant.underlined;
  // Neither has a line round it; the one under a field is antUnderline's.
  if (underlined || variant == AntFieldVariant.borderless) {
    return AntFace(
      fill:
          part.look.backgroundColor ??
          (underlined && part.isDisabled ? c.fillTertiary : clear),
      radius: underlined ? 0 : part.radius,
      corners: underlined
          ? null
          : part.look.borderRadius?.resolve(part.direction),
    );
  }
  final AntFace face;
  if (part.isDisabled) {
    face = AntFace(
      fill: c.fillTertiary,
      line: wrong ? tone.base : c.border,
      radius: part.radius,
    );
  } else if (variant == AntFieldVariant.filled) {
    face = AntFace(
      fill: active
          ? c.container
          : wrong
          ? (part.isHovered ? tone.bgHover : tone.bg)
          : part.isHovered
          ? c.fillSecondary
          : c.fillTertiary,
      line: active ? tone.base : null,
      radius: part.radius,
    );
  } else {
    face = AntFace(
      fill: c.container,
      line: active
          ? tone.base
          : part.isHovered
          ? (wrong ? tone.borderHover : tone.hover)
          : wrong
          ? tone.base
          : c.border,
      radius: part.radius,
      glow: active ? tone.outline : null,
    );
  }
  return part.face(face, ring: false);
}

/// The styles a field reads, the nearest first: [own], then the [theme]'s. One
/// without a box takes the words from the theme and nothing of the box. Not
/// exported.
AntLayers antFieldLayers(
  AntStyle? own,
  AntStyle? theme,
  AntFieldVariant variant,
) => [
  own,
  theme == null || variant != AntFieldVariant.borderless
      ? theme
      : AntStyle(
          foregroundColor: theme.foregroundColor,
          iconColor: theme.iconColor,
          textStyle: theme.textStyle,
          iconSize: theme.iconSize,
          minimumSize: theme.minimumSize,
          mouseCursor: theme.mouseCursor,
        ),
];

/// [child] with the one line of an underlined field. Not exported.
Widget antUnderline(
  AntPart part, {
  required AntFieldVariant variant,
  required bool active,
  required Widget child,
}) {
  if (variant != AntFieldVariant.underlined) return child;
  final c = part.colors;
  final tone = part.isError ? c.error : c.primary;
  final still = rawReduceMotionOf(part.context);
  return AnimatedContainer(
    duration: still ? Duration.zero : antMid,
    curve: antEaseInOut,
    foregroundDecoration: BoxDecoration(
      border: Border(
        bottom: part.rimOr(
          part.isDisabled
              ? c.border
              : active
              ? tone.base
              : part.isHovered
              ? tone.hover
              : part.isError
              ? tone.base
              : c.border,
        ),
      ),
    ),
    child: child,
  );
}

/// The room between a field's edge and its text. Not exported.
double antFieldEdge(AntPart part, AntFieldVariant variant) {
  final edge = switch (part.size) {
    AntSize.small => 8.0,
    AntSize.middle => part.metrics.sm,
    AntSize.large => 12.0,
  };
  return switch (variant) {
    // Without the line that would be round it.
    AntFieldVariant.borderless || AntFieldVariant.underlined => edge - 1,
    _ => edge,
  };
}

/// The colour of what stands beside a field's text. Not exported.
Color antAside(AntPart part) => part.isDisabled
    ? part.colors.textQuaternary
    : part.isError
    ? part.colors.error.base
    : part.colors.text;

/// The styles of a field, from the nearest. Not exported.
typedef AntLayers = List<AntStyle?>;
