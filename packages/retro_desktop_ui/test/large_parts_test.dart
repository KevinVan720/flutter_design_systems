// The large parts as Retro Desktop draws them: they behave as in every design system.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => RetroDesktopApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideFillInset: 3,
      slideToConfirm: (label, onConfirm) =>
          RetroDesktopSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          RetroDesktopHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          RetroDesktopMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          RetroDesktopThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) =>
          RetroDesktopBoard<String>(
            columns: columns,
            labelOf: (item) => item,
            itemBuilder: itemBuilder,
            onMove: onMove,
            canMove: canMove,
          ),
      textField: (label, controller, suggestion) => RetroDesktopTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => RetroDesktopTextArea(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) => RetroDesktopDataTable<String>(
        controller: controller,
        cellText: (row, column) => column.id == 'name' ? row : '40',
        detailBuilder: detailBuilder,
        selectable: false,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          RetroDesktopMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: retroDesktopLoadFonts,
  );
}
