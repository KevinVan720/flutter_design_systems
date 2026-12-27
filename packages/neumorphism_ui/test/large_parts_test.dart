// The large parts as Neumorphism draws them: they behave as in every design system.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => NeumorphicApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideToConfirm: (label, onConfirm) =>
          NeumorphicSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          NeumorphicHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          NeumorphicMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          NeumorphicThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => NeumorphicBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => NeumorphicTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => NeumorphicTextArea(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) => NeumorphicDataTable<String>(
        controller: controller,
        cell: (row, column) => column.id == 'name' ? row : '40',
        detailBuilder: detailBuilder,
        selectable: false,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          NeumorphicMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: neumorphicLoadFonts,
  );
}
