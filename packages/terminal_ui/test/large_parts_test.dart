// The large parts as Terminal draws them: they behave as in every design system,
// and move from cell to cell.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => TermApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideFillInset: 4,
      slideToConfirm: (label, onConfirm) =>
          TermSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          TermHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          TermMentions(triggers: triggers, child: child),
      thumbnail: (images, index) => TermThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => TermBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => TermTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => TermTextField(
        labelText: label,
        controller: controller,
        lines: 3,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) => TermDataTable<String>(
        controller: controller,
        cellBuilder: (context, row, column) =>
            Text(column.id == 'name' ? row : '40'),
        detailBuilder: detailBuilder,
        selectable: false,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          TermMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: termLoadFonts,
  );
}
