// The large parts as Minimal draws them: they behave as in every design system.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => MinimalApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideFillInset: 4,
      slideToConfirm: (label, onConfirm) =>
          MinimalSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          MinimalHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          MinimalMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          MinimalThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => MinimalBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => MinimalTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => MinimalTextArea(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      composer: (controller, suggestion) => MinimalComposer(
        controller: controller,
        suggestion: suggestion,
        onSend: (_) {},
      ),
      // Minimal's table keeps a controller of its own over the same rows.
      dataTable: (controller, detailBuilder) => MinimalDataTable<String>(
        rows: controller.rows,
        columns: [
          for (final column in controller.columns)
            MinimalDataColumn(
              column.label,
              value: (row) => column.id == 'name' ? row : '40',
              sortKey: column.sortKey,
              numeric: column.numeric,
            ),
        ],
        selectable: false,
        detailBuilder: detailBuilder,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          MinimalMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: minimalLoadFonts,
  );
}
