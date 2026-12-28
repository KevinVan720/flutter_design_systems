// The large parts as Ledger draws them: they behave as in every design system.
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => LedgerApp(
        currency: 'USD',
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      // Nothing fills behind its knob.
      slideFillInset: null,
      slideToConfirm: (label, onConfirm) =>
          LedgerSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          LedgerHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          LedgerMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          LedgerThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => LedgerBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => LedgerTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => LedgerTextArea(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      composer: (controller, suggestion) =>
          LedgerComposer(controller: controller, suggestion: suggestion),
      dataTable: (controller, detailBuilder) => LedgerDataTable<String>(
        controller: controller,
        cellText: (row, column) => column.id == 'name' ? row : '40',
        selectable: false,
        detailBuilder: detailBuilder,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          LedgerStackBar(
            semanticLabel: 'Storage',
            parts: [
              for (final part in parts)
                LedgerStackPart.named(
                  part.label,
                  part.value,
                  color: part.color,
                ),
            ],
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: ledgerLoadFonts,
  );
}
