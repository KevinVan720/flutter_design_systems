// The large parts as Gloss draws them: they behave as in every design system.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => GlossApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideFillInset: 3,
      slideKnobLikeTrack: true,
      slideToConfirm: (label, onConfirm) =>
          GlossSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          GlossHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          GlossMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          GlossThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => GlossBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => GlossTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => GlossTextArea(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) =>
          _Table(controller: controller, detailBuilder: detailBuilder),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          GlossMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: glossLoadFonts,
  );
}

// Gloss's table takes a controller of its own, with a share of the width for each
// column: one over the same rows.
class _Table extends StatefulWidget {
  const _Table({required this.controller, required this.detailBuilder});

  final RawDataTableController<String> controller;
  final Widget? Function(BuildContext context, String row) detailBuilder;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  late final GlossTableController<String> _rows = GlossTableController(
    rows: widget.controller.rows,
    columns: [
      for (final column in widget.controller.columns)
        GlossDataColumn(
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
  Widget build(BuildContext context) => GlossDataTable<String>(
    controller: _rows,
    cell: (row, column) => column == 'name' ? row : '40',
    detailBuilder: widget.detailBuilder,
    selectable: false,
  );
}
