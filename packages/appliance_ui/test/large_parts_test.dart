// The large parts as Appliance draws them: they behave as in every design system.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => ApplianceApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideFillInset: 4,
      slideKnobLikeTrack: true,
      slideToConfirm: (label, onConfirm) =>
          ApplianceSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          ApplianceHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          ApplianceMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          ApplianceThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => ApplianceBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => ApplianceTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => ApplianceTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
        minLines: 3,
        maxLines: null,
      ),
      dataTable: (controller, detailBuilder) => ApplianceDataTable<String>(
        controller: controller,
        cellText: (row, column) => column.id == 'name' ? row : '40',
        detailBuilder: detailBuilder,
        selectable: false,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          ApplianceMeter.parts(
            parts,
            label: const Text('Storage'),
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: applianceLoadFonts,
  );
}
