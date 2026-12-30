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

/// Rows below each other with lines between them, such as [AntListItem]s.
///
/// On a phone it has the full width, or is a card with [inset].
///
/// It doesn't scroll: put it in a scroll view when it is long.
///
/// ```dart
/// AntList(
///   header: const Text('Today'),
///   children: [
///     for (final task in tasks)
///       AntListItem(
///         title: Text(task.name),
///         description: Text(task.project),
///         onPressed: () => open(task),
///       ),
///   ],
/// )
/// ```
///
/// {@category Containers}
class AntList extends StatelessWidget {
  /// A list of [children].
  const AntList({
    super.key,
    this.header,
    this.footer,
    this.bordered = false,
    this.inset = false,
    this.split = true,
    this.size = AntSize.middle,
    this.semanticLabel,
    this.style,
    required this.children,
  });

  /// What is above the rows, such as a title.
  final Widget? header;

  /// What is below the rows.
  final Widget? footer;

  /// Whether it has a border on a desktop.
  final bool bordered;

  /// Whether it is a card with space around it on a phone.
  final bool inset;

  /// Whether a line is between two rows.
  final bool split;

  /// The size of the rows on a desktop.
  final AntSize size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.listStyle]. `sideColor` is also for the
  /// lines between the rows.
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius` and `shadows`.
  final AntStyle? style;

  /// The rows, usually [AntListItem]s.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).listStyle,
    ], const {});
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: part.isMobile ? _phone(part) : _wide(part),
    );
  }

  Widget _rows({required AntRowPlace Function(int i, Widget child) place}) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final (i, child) in children.indexed) place(i, child)],
      );

  Widget _wide(AntPart part) {
    final c = part.colors;
    final line = part.look.sideColor ?? c.split;
    final room = switch (size) {
      AntSize.small => EdgeInsets.symmetric(
        horizontal: part.metrics.sm + 4,
        vertical: part.metrics.xs,
      ),
      AntSize.middle => EdgeInsets.symmetric(
        horizontal: bordered ? part.metrics.lg : 0,
        vertical: part.metrics.sm,
      ),
      AntSize.large => EdgeInsets.symmetric(
        horizontal: part.metrics.lg,
        vertical: part.metrics.sm + 4,
      ),
    };
    final headRoom = EdgeInsets.symmetric(
      horizontal: bordered ? room.horizontal / 2 : 0,
      vertical: size == AntSize.middle ? part.metrics.sm : room.vertical / 2,
    );
    final face = AntFace(
      fill: part.look.backgroundColor ?? c.container.withValues(alpha: 0),
      line: bordered ? part.look.sideColor ?? c.border : null,
      radius: bordered ? part.corners.lg : 0,
      corners: part.look.borderRadius?.resolve(part.direction),
    );
    final last = children.length - 1;
    Widget lined(Widget child, {required bool below}) => DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: below ? BorderSide(color: line) : BorderSide.none,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: below ? 1 : 0),
        child: child,
      ),
    );
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header case final header?)
          lined(
            below: split,
            Padding(
              padding: headRoom,
              child: Semantics(
                header: true,
                child: DefaultTextStyle(style: part.type.base, child: header),
              ),
            ),
          ),
        _rows(
          place: (i, child) => AntRowPlace(
            padding: room,
            size: size,
            line: split && (i < last || footer != null) ? line : null,
            lineInset: 0,
            child: child,
          ),
        ),
        if (footer case final footer?)
          Padding(
            padding: headRoom,
            child: DefaultTextStyle(style: part.type.base, child: footer),
          ),
      ],
    );
    return AntSurface(
      face: bordered ? part.rimmed(face) : face,
      child: bordered
          ? Padding(
              padding: const EdgeInsets.all(1),
              child: RawClipRRect(
                borderRadius: part.cornersOf(face),
                child: column,
              ),
            )
          : column,
    );
  }

  Widget _phone(AntPart part) {
    final c = part.colors;
    final line = part.look.sideColor ?? c.border;
    final edge = part.rimOr(c.border);
    final last = children.length - 1;
    final quiet = part.type.base.copyWith(
      color: c.textTertiary,
      height: antOwnLine,
    );
    final face = AntFace(
      fill: part.look.backgroundColor ?? c.container,
      radius: inset ? part.corners.lg : 0,
      corners: part.look.borderRadius?.resolve(part.direction),
    );
    Widget body = RawClipRRect(
      borderRadius: part.cornersOf(face),
      child: _rows(
        place: (i, child) => AntRowPlace(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          size: size,
          line: split && i < last ? line : null,
          lineInset: 12,
          child: child,
        ),
      ),
    );
    if (!inset) {
      body = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(border: Border.symmetric(horizontal: edge)),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: edge.width),
          child: body,
        ),
      );
    }
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header case final header?)
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(inset ? 0 : 12, 8, 12, 8),
            child: Semantics(
              header: true,
              child: DefaultTextStyle(style: quiet, child: header),
            ),
          ),
        AntSurface(face: inset ? part.rimmed(face) : face, child: body),
        if (footer case final footer?)
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(inset ? 0 : 12, 8, 12, 8),
            child: DefaultTextStyle(style: quiet, child: footer),
          ),
      ],
    );
    return inset
        ? Padding(padding: const EdgeInsets.all(12), child: column)
        : column;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(FlagProperty('bordered', value: bordered, ifTrue: 'bordered'))
      ..add(FlagProperty('inset', value: inset, ifTrue: 'inset'))
      ..add(EnumProperty<AntSize>('size', size))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// The place of a row in its list.
class AntRowPlace extends InheritedWidget {
  /// Tells the row [child].
  const AntRowPlace({
    super.key,
    required this.padding,
    required this.size,
    required this.line,
    required this.lineInset,
    required super.child,
  });

  /// The space inside the row.
  final EdgeInsets padding;

  /// The size of the rows.
  final AntSize size;

  /// The colour of the line below it; null for none.
  final Color? line;

  /// The space before that line.
  final double lineInset;

  /// The place of the row above [context]; null outside a list.
  static AntRowPlace? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AntRowPlace>();

  @override
  bool updateShouldNotify(AntRowPlace old) =>
      old.padding != padding ||
      old.size != size ||
      old.line != line ||
      old.lineInset != lineInset;
}

/// A row of an [AntList], with a title and, if you like, a description, an icon
/// and something at the end.
///
/// ```dart
/// AntListItem(
///   title: const Text('Proof the studio map'),
///   description: const Text('Open studio'),
///   leading: const AntIcon(AntIcons.fileOutlined),
///   onPressed: openTask,
/// )
/// ```
///
/// {@category Containers}
class AntListItem extends StatelessWidget {
  /// A row with [title].
  const AntListItem({
    super.key,
    required this.title,
    this.description,
    this.leading,
    this.extra,
    this.arrow,
    this.onPressed,
    this.onLongPress,
    this.isSelected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.statesController,
    this.style,
  });

  /// The title.
  final Widget title;

  /// A second line below the title.
  final Widget? description;

  /// What is before the text, such as an icon, a picture or a checkbox.
  final Widget? leading;

  /// What is at the end, such as a short text, a switch or a button.
  final Widget? extra;

  /// Whether it has an arrow at the end, for a row that opens a page. When
  /// null, a row that can be pressed has one on a phone.
  final bool? arrow;

  /// Called when pressed; null for a row that only shows something.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Whether it is the item shown beside the list.
  final bool isSelected;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; the texts when null.
  final String? semanticLabel;

  /// The focus node of a row that can be pressed; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [AntThemeData.listItemStyle]. Of `minimumSize` it uses
  /// only the height.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).listItemStyle];
    if (onPressed == null && onLongPress == null) {
      return MergeSemantics(
        child: _row(
          context,
          AntPart(context, layers, {
            if (isSelected) WidgetState.selected,
            if (!enabled) WidgetState.disabled,
          }),
        ),
      );
    }
    final apart = extra != null || leading != null;
    return RawButton(
      onPressed: enabled ? onPressed ?? () {} : null,
      onLongPress: enabled ? onLongPress : null,
      selected: isSelected,
      semanticSelected: isSelected ? true : null,
      semanticLabel: semanticLabel,
      // What can be pressed on it is reached apart from it.
      mergeSemantics: !apart,
      focusNode: focusNode,
      statesController: statesController,
      mouseCursor: AntPart.cursor(layers, enabled: enabled),
      builder: (context, states, _) =>
          _row(context, AntPart(context, layers, states)),
    );
  }

  Widget _row(BuildContext context, AntPart part) {
    final c = part.colors;
    final phone = part.isMobile;
    final place = AntRowPlace.maybeOf(context);
    final presses = onPressed != null || onLongPress != null;
    final room =
        place?.padding ??
        EdgeInsets.symmetric(
          horizontal: phone ? 12 : part.metrics.base,
          vertical: 12,
        );
    final Color fill;
    if (isSelected) {
      fill = part.isHovered ? c.primary.bgHover : c.primary.bg;
    } else if (phone) {
      fill = c.border.withValues(alpha: presses && part.isPressed ? null : 0);
    } else {
      fill = presses && part.isPressed
          ? c.fillSecondary
          : c.fillTertiary.withValues(
              alpha: presses && part.isHovered ? null : 0,
            );
    }
    // A phone's row is pale as a whole when it is off.
    final ink = part.ink(phone ? c.text : part.inkOwn);
    final type = phone ? part.type.large : part.type.base;
    final line = type.fontSize! * type.height!;
    final quiet = phone
        ? part.type.small.copyWith(color: c.textTertiary)
        : part.type.base.copyWith(
            color: part.isDisabled ? c.textQuaternary : c.textTertiary,
          );
    final more = description;
    final end = extra;
    final leads = arrow ?? (phone && presses);
    final words = more == null
        ? title
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: phone ? 0 : 4,
            children: [
              // A name over its line is strong on a computer.
              if (phone)
                title
              else
                DefaultTextStyle.merge(
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  child: title,
                ),
              DefaultTextStyle(style: quiet, child: more),
            ],
          );
    // A name of its own is said in their place.
    final said = semanticLabel == null ? words : ExcludeSemantics(child: words);
    final row = Padding(
      padding: part.padding(room),
      child: AntWords(
        style: part.text(type, ink),
        icon: part.iconInk(ink),
        iconSize: part.look.iconSize ?? (phone ? 24 : null),
        child: Row(
          children: [
            Expanded(
              child: RawBesideOrUnder(
                spacing: phone ? 12 : part.metrics.base,
                underSpacing: 4,
                end: end == null
                    ? null
                    : DefaultTextStyle.merge(
                        style: phone
                            ? part.type.base.copyWith(
                                color: c.textTertiary,
                                height: 1.5,
                              )
                            : part.type.base.copyWith(color: ink),
                        child: IconTheme.merge(
                          data: IconThemeData(
                            color: phone ? c.textTertiary : ink,
                          ),
                          child: end,
                        ),
                      ),
                child: Row(
                  crossAxisAlignment: phone || more == null
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    if (leading case final sign?) ...[
                      if (!phone && more != null && sign is AntIcon)
                        SizedBox(
                          height: MediaQuery.textScalerOf(context).scale(line),
                          child: Center(widthFactor: 1, child: sign),
                        )
                      else
                        sign,
                      SizedBox(width: phone ? 12 : part.metrics.base),
                    ],
                    Expanded(child: said),
                  ],
                ),
              ),
            ),
            if (leads) ...[
              SizedBox(width: phone ? 4 : part.metrics.xs),
              phone
                  ? AntIcon(AntMarks.right, size: 19, color: c.textQuaternary)
                  : AntIcon(
                      AntIcons.rightOutlined,
                      size: part.type.small.fontSize,
                      color: c.textTertiary,
                    ),
            ],
          ],
        ),
      ),
    );
    final under = place?.line;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: under == null
          ? const BoxDecoration()
          : _Under(under, place!.lineInset, part.direction),
      child: AntSurface(
        face: part.rimmed(
          AntFace(
            fill: part.look.backgroundColor ?? fill,
            line: part.look.sideColor,
            radius: 0,
            corners: part.look.borderRadius?.resolve(part.direction),
            focus: part.isFocused && !part.isDisabled,
            focusGap: -3,
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: part.look.minimumSize?.height ?? 0,
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: under == null ? 0 : 1),
            child: antPale(part, row),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('isSelected', value: isSelected, ifTrue: 'chosen'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'off'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// A line under a row, from where its words begin.
class _Under extends Decoration {
  const _Under(this.color, this.inset, this.direction);

  final Color color;
  final double inset;
  final TextDirection direction;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _UnderPainter(this);

  @override
  bool operator ==(Object other) =>
      other is _Under &&
      other.color == color &&
      other.inset == inset &&
      other.direction == direction;

  @override
  int get hashCode => Object.hash(color, inset, direction);
}

class _UnderPainter extends BoxPainter {
  _UnderPainter(this.line);

  final _Under line;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final box = offset & configuration.size!;
    final ltr = line.direction == TextDirection.ltr;
    canvas.drawRect(
      Rect.fromLTRB(
        box.left + (ltr ? line.inset : 0),
        box.bottom - 1,
        box.right - (ltr ? 0 : line.inset),
        box.bottom,
      ),
      Paint()..color = line.color,
    );
  }
}
