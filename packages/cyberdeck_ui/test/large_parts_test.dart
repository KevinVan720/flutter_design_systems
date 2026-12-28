// The large parts as Cyberdeck draws them: they behave as in every design system.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => CyberdeckApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      // Nothing fills behind its knob.
      slideFillInset: null,
      slideToConfirm: (label, onConfirm) =>
          CyberdeckSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          CyberdeckHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          CyberdeckMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          CyberdeckThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => CyberdeckBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => CyberdeckTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => CyberdeckTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
        minLines: 3,
        maxLines: null,
      ),
      dataTable: (controller, detailBuilder) => CyberdeckDataTable<String>(
        controller: controller,
        cellBuilder: (context, row, column) =>
            Text(column.id == 'name' ? row : '40'),
        detailBuilder: detailBuilder,
        selectable: false,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          CyberdeckMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: cyberdeckLoadFonts,
  );
}
