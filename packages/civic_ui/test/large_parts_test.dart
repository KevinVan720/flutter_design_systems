// The large parts as Civic draws them: they behave as in every design system.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => CivicApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideToConfirm: (label, onConfirm) =>
          CivicSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          CivicHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          CivicMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          CivicThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => CivicBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => CivicTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => CivicTextArea(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) => CivicTable<String>(
        controller: controller,
        cellBuilder: (context, row, column) =>
            Text(column.id == 'name' ? row : '40'),
        detailBuilder: detailBuilder,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          CivicMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: civicLoadFonts,
  );
}
