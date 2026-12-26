// The large parts as Material Expressive draws them: they behave as in every design system.
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => ExpressiveApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideToConfirm: (label, onConfirm) =>
          ExpressiveSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          ExpressiveHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          ExpressiveMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          ExpressiveThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => ExpressiveBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => ExpressiveTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => ExpressiveTextArea(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) => ExpressiveDataTable<String>(
        controller: controller,
        selectable: false,
        cellBuilder: (context, row, column) =>
            Text(column.id == 'name' ? row : '40'),
        detailBuilder: detailBuilder,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          ExpressiveMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            format: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: expressiveLoadFonts,
  );
}
