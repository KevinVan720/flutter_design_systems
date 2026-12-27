// The large parts as Keycap draws them: they behave as in every design system.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => KeycapApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideToConfirm: (label, onConfirm) =>
          KeycapSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          KeycapHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          KeycapMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          KeycapThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => KeycapBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => KeycapTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => KeycapTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
        minLines: 3,
        maxLines: null,
      ),
      dataTable: (controller, detailBuilder) => KeycapDataTable<String>(
        controller: controller,
        cellText: (row, column) => column.id == 'name' ? row : '40',
        detailBuilder: detailBuilder,
        selectable: false,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          KeycapMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: keycapLoadFonts,
  );
}
