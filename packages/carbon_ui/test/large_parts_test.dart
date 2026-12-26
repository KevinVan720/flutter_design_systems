// The large parts as Carbon draws them: they behave as in every design system.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

// Carbon's table wants a controller of its own kind, one for each it is given.
final _tables = Expando<CarbonTableController<String>>();

CarbonTableController<String> _over(RawDataTableController<String> given) {
  final own = CarbonTableController<String>(
    rows: given.rows,
    columns: [
      for (final column in given.columns)
        CarbonDataColumn(
          id: column.id,
          label: column.label,
          sortKey: column.sortKey,
          numeric: column.numeric,
        ),
    ],
  );
  addTearDown(own.dispose);
  return own;
}

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => CarbonApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideToConfirm: (label, onConfirm) =>
          CarbonSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          CarbonHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          CarbonMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          CarbonThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => CarbonBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => CarbonTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => CarbonTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
        maxLines: 4,
      ),
      dataTable: (controller, detailBuilder) => CarbonDataTable<String>(
        controller: _tables[controller] ??= _over(controller),
        cell: (row, column) => column == 'name' ? row : '40',
        selectable: false,
        detailBuilder: detailBuilder,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          CarbonMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: carbonLoadFonts,
  );
}
