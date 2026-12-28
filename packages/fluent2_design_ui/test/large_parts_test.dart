// The large parts as Fluent 2 draws them: they behave as in every design system.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => Fluent2App(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideKnobLikeTrack: true,
      slideToConfirm: (label, onConfirm) =>
          Fluent2SlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          Fluent2HoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          Fluent2Mentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          Fluent2Thumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => Fluent2Board<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => Fluent2TextField(
        semanticLabel: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => Fluent2TextArea(
        semanticLabel: label,
        controller: controller,
        suggestion: suggestion,
      ),
      composer: (controller, suggestion) => Fluent2Composer(
        controller: controller,
        suggestion: suggestion,
        onSend: (_) {},
      ),
      dataTable: (controller, detailBuilder) => Fluent2DataGrid<String>(
        controller: controller,
        cell: (row, column) => column.id == 'name' ? row : '40',
        selectable: false,
        detailBuilder: detailBuilder,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          Fluent2SegmentBar(
            semanticLabel: 'Storage',
            segments: [
              for (final part in parts)
                Fluent2SegmentBarPart(part.label, part.value),
            ],
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: fluent2LoadFonts,
  );
}
