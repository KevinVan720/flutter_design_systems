import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';

/// One wheel of an [AntPicker]: how many rows it has and what each says.
///
/// {@category Inputs}
typedef AntPickerColumn = RawPickerColumn;

/// Wheels beside each other, each turned to one of its rows: what a phone
/// chooses from. [showAntPicker] shows them at the window's foot.
///
/// A finger or a pointer turns a wheel; the arrow keys step it.
///
/// ```dart
/// AntPicker(
///   semanticLabel: 'Length',
///   columns: [
///     AntPickerColumn(itemCount: 24, itemLabel: (i) => '$i h'),
///     AntPickerColumn(itemCount: 60, itemLabel: (i) => '$i min'),
///   ],
///   selection: [hours, minutes],
///   onChanged: (next) => setState(() {
///     hours = next[0];
///     minutes = next[1];
///   }),
/// )
/// ```
///
/// {@category Inputs}
class AntPicker extends StatelessWidget {
  /// [columns] turned to [selection].
  const AntPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.visibleItemCount = 7,
    this.semanticLabel,
    this.autofocus = false,
    this.style,
  });

  /// The wheels.
  final List<AntPickerColumn> columns;

  /// The row each wheel is turned to.
  final List<int> selection;

  /// Called with the rows as a wheel comes to rest; null turns them off.
  final ValueChanged<List<int>>? onChanged;

  /// How many rows a wheel shows.
  final int visibleItemCount;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Whether the first wheel takes the focus when it opens.
  final bool autofocus;

  /// Its look over [AntThemeData.pickerStyle]: the ground, the lines round the
  /// row in the middle and the words.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).pickerStyle];
    final part = AntPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = part.colors;
    final words = _words(part);
    final row = antPickerRow(part);
    final ground = part.look.backgroundColor ?? c.container;
    return RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: row,
      visibleItemCount: visibleItemCount,
      // A flat band of rows, not a drum.
      diameterRatio: 100,
      perspective: 0.00001,
      squeeze: 1,
      motion: const RawMotion.spring(dampingRatio: 0.84, stiffness: 500),
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      itemBuilder: (context, item) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Center(
          child: Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: part.text(
              words,
              part.ink(
                item.enabled && !part.isDisabled ? c.text : c.textQuaternary,
              ),
            ),
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => Stack(
        alignment: Alignment.center,
        children: [
          wheel,
          // The ring of focus is round the row in the middle.
          IgnorePointer(
            child: AntSurface(
              face: AntFace(
                fill: ground.withValues(alpha: 0),
                radius: part.corners.sm,
                // A finger that opened it brings no ring.
                focus:
                    details.states.contains(WidgetState.focused) &&
                    FocusManager.instance.highlightMode ==
                        FocusHighlightMode.traditional,
                focusGap: -3,
              ),
              child: SizedBox(height: row, width: double.infinity),
            ),
          ),
        ],
      ),
      layoutBuilder: (context, wheels) => ColoredBox(
        color: ground,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: _Veil(
            ground: ground,
            line: part.look.sideColor ?? c.border,
            row: row,
          ),
          child: Row(
            children: [for (final wheel in wheels) Expanded(child: wheel)],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IterableProperty<int>('selection', selection))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The ground laid over the rows away from the middle, thicker with every row,
// and the two lines round the one in the middle.
class _Veil extends Decoration {
  const _Veil({required this.ground, required this.line, required this.row});

  final Color ground, line;
  final double row;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _VeilPainter(this);

  @override
  bool operator ==(Object other) =>
      other is _Veil &&
      other.ground == ground &&
      other.line == line &&
      other.row == row;

  @override
  int get hashCode => Object.hash(ground, line, row);
}

class _VeilPainter extends BoxPainter {
  _VeilPainter(this.veil);

  final _Veil veil;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final box = offset & configuration.size!;
    final middle = Rect.fromCenter(
      center: box.center,
      width: box.width,
      height: veil.row,
    );
    void half(Rect part, Alignment from, Alignment to) => canvas.drawRect(
      part,
      Paint()
        ..shader = LinearGradient(
          begin: from,
          end: to,
          colors: [
            for (final share in const [0.6, 0.8, 1.0])
              veil.ground.withValues(alpha: share),
          ],
        ).createShader(part),
    );
    half(
      Rect.fromLTRB(box.left, box.top, box.right, middle.top),
      Alignment.bottomCenter,
      Alignment.topCenter,
    );
    half(
      Rect.fromLTRB(box.left, middle.bottom, box.right, box.bottom),
      Alignment.topCenter,
      Alignment.bottomCenter,
    );
    final line = Paint()..color = veil.line;
    canvas
      ..drawRect(Rect.fromLTWH(middle.left, middle.top, middle.width, 1), line)
      ..drawRect(
        Rect.fromLTWH(middle.left, middle.bottom - 1, middle.width, 1),
        line,
      );
  }
}

/// How high a row of a wheel is. Not exported.
double antPickerRow(AntPart part) => math.max(
  34,
  MediaQuery.textScalerOf(part.context).scale(_words(part).fontSize!) * 1.5,
);

TextStyle _words(AntPart part) => part.isMobile
    ? part.type.large.copyWith(fontSize: part.type.large.fontSize! * 16 / 17)
    : part.type.base;

/// The panel round a picker's wheels: Cancel and Confirm over them, a title
/// between the two. Not exported.
class AntPickerPanel extends StatefulWidget {
  /// Wheels turned to [initial].
  const AntPickerPanel({
    super.key,
    required this.columnsAt,
    required this.initial,
    required this.title,
    required this.semanticLabel,
    required this.onCancel,
    required this.onConfirm,
    this.style,
  });

  /// The wheels while they are turned to these rows.
  final List<AntPickerColumn> Function(List<int> rows) columnsAt;

  /// The rows they start at.
  final List<int> initial;

  /// Words between the two buttons.
  final Widget? title;

  /// The wheels' name.
  final String? semanticLabel;

  /// Closes it unchanged.
  final VoidCallback onCancel;

  /// Takes the rows the wheels are turned to.
  final ValueChanged<List<int>> onConfirm;

  /// Its look.
  final AntStyle? style;

  @override
  State<AntPickerPanel> createState() => _AntPickerPanelState();
}

class _AntPickerPanelState extends State<AntPickerPanel> {
  late List<int> _rows = widget.initial;

  // A wheel can have fewer rows after another one turned: a month its days.
  void _turned(List<int> rows) => setState(() {
    final columns = widget.columnsAt(rows);
    _rows = [
      for (final (i, row) in rows.indexed)
        math.min(row, columns[i].itemCount - 1),
    ];
  });

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      widget.style,
      AntTheme.of(context).pickerStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final face = AntFace(
      fill: part.isMobile ? c.container : c.elevated,
      corners: BorderRadius.vertical(top: Radius.circular(part.corners.lg)),
    );
    final title = widget.title;
    return part.surface(
      face,
      child: ClipRRect(
        borderRadius: part.cornersOf(face),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    _HeadButton(
                      label: words.cancelButtonLabel,
                      onPressed: widget.onCancel,
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: title == null
                            ? null
                            : Semantics(
                                header: true,
                                child: DefaultTextStyle(
                                  style: part.type.base.copyWith(
                                    height: antOwnLine,
                                  ),
                                  textAlign: TextAlign.center,
                                  child: title,
                                ),
                              ),
                      ),
                    ),
                    _HeadButton(
                      label: words.okButtonLabel,
                      onPressed: () => widget.onConfirm(_rows),
                    ),
                  ],
                ),
              ),
              AntHairline(color: c.border),
              Flexible(
                child: ClipRect(
                  child: SizedBox(
                    // Seven rows and a half of the ones above and below.
                    height: antPickerRow(part) * 257.5 / 34,
                    child: OverflowBox(
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: AntPicker(
                        columns: widget.columnsAt(_rows),
                        selection: _rows,
                        onChanged: _turned,
                        visibleItemCount: 9,
                        semanticLabel: widget.semanticLabel,
                        autofocus: true,
                        style: widget.style,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeadButton extends StatelessWidget {
  const _HeadButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    mouseCursor: SystemMouseCursors.click,
    builder: (context, states, _) {
      final part = AntPart(context, const [], states);
      final c = part.colors;
      return AntPressable(
        child: part.surface(
          AntFace(
            fill: c.container.withValues(alpha: 0),
            radius: part.corners.sm,
            focusGap: -3,
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Opacity(
              opacity: part.isPressed ? 0.5 : 1,
              child: Text(
                label,
                style: part.type.base.copyWith(
                  color: c.primary.base,
                  height: antOwnLine,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Shows an [AntPicker] at the window's foot, turned to [selection], and gives
/// the rows it is confirmed at; null when it is cancelled.
///
/// ```dart
/// final rows = await showAntPicker(
///   context: context,
///   title: const Text('Project'),
///   columns: [
///     AntPickerColumn(
///       itemCount: projects.length,
///       itemLabel: (i) => projects[i].name,
///     ),
///   ],
///   selection: [chosen],
/// );
/// ```
///
/// {@category Inputs}
Future<List<int>?> showAntPicker({
  required BuildContext context,
  required List<AntPickerColumn> columns,
  required List<int> selection,
  Widget? title,
  String? semanticLabel,
  AntStyle? style,
}) => Navigator.of(context, rootNavigator: true).push<List<int>>(
  antPickerRoute(
    context,
    columnsAt: (_) => columns,
    selection: selection,
    title: title,
    semanticLabel: semanticLabel,
    style: style,
  ),
);

/// The route of a picker. Not exported.
Route<List<int>> antPickerRoute(
  BuildContext context, {
  required List<AntPickerColumn> Function(List<int> rows) columnsAt,
  required List<int> selection,
  Widget? title,
  String? semanticLabel,
  AntStyle? style,
  ValueChanged<List<int>>? onConfirm,
}) {
  final theme = AntTheme.of(context);
  return RawBottomSheetRoute<List<int>>(
    motion: antPopupMotion,
    barrierBuilder: antMask(
      theme.colors.mask,
      motion: antPopupMotion,
      phone: true,
    ),
    barrierColor: theme.colors.mask,
    semanticLabel: semanticLabel,
    coversNavigationBar: true,
    // The wheels are dragged, not the panel.
    enableDrag: false,
    builder: (context, details) => antThemed(
      theme,
      Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: AntPickerPanel(
            columnsAt: columnsAt,
            initial: selection,
            title: title,
            semanticLabel: semanticLabel,
            onCancel: details.close,
            onConfirm: onConfirm ?? (rows) => Navigator.of(context).pop(rows),
            style: style,
          ),
        ),
      ),
    ),
  );
}
