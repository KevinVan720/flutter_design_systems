// The large parts as Sketch draws them: they behave as in every design system.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => SketchApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideFillInset: 1,
      slideToConfirm: (label, onConfirm) =>
          SketchSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          SketchHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          SketchMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          SketchThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => SketchBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => SketchTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => SketchTextField(
        labelText: label,
        controller: controller,
        minLines: 3,
        maxLines: 6,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) =>
          _Table(controller: controller, detailBuilder: detailBuilder),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          SketchMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: sketchLoadFonts,
  );
}

// Sketch's table takes a controller of its own, with a share of the width for each
// column: one over the same rows.
class _Table extends StatefulWidget {
  const _Table({required this.controller, required this.detailBuilder});

  final RawDataTableController<String> controller;
  final Widget? Function(BuildContext context, String row) detailBuilder;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  late final SketchTableController<String> _rows = SketchTableController(
    rows: widget.controller.rows,
    columns: [
      for (final column in widget.controller.columns)
        SketchDataColumn(
          id: column.id,
          label: column.label,
          sortKey: column.sortKey,
          numeric: column.numeric,
        ),
    ],
  );

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SketchDataTable<String>(
    controller: _rows,
    cell: (row, column) => column == 'name' ? row : '40',
    detailBuilder: widget.detailBuilder,
    selectable: false,
  );
}
