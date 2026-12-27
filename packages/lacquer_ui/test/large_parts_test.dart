// The large parts as Lacquer draws them: they behave as in every design system.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => LacquerApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideToConfirm: (label, onConfirm) =>
          LacquerSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          LacquerHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          LacquerMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          LacquerThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => LacquerBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => LacquerTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => LacquerTextArea(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) =>
          _Table(controller: controller, detailBuilder: detailBuilder),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          LacquerMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: lacquerLoadFonts,
  );
}

// Lacquer's table takes a controller of its own, with a share of the width for each
// column: one over the same rows.
class _Table extends StatefulWidget {
  const _Table({required this.controller, required this.detailBuilder});

  final RawDataTableController<String> controller;
  final Widget? Function(BuildContext context, String row) detailBuilder;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  late final LacquerTableController<String> _rows = LacquerTableController(
    rows: widget.controller.rows,
    columns: [
      for (final column in widget.controller.columns)
        LacquerDataColumn(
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
  Widget build(BuildContext context) => LacquerDataTable<String>(
    controller: _rows,
    cellBuilder: (context, row, column) => Text(column == 'name' ? row : '40'),
    detailBuilder: widget.detailBuilder,
    selectable: false,
  );
}
