// The large parts as Nothing draws them: they behave as in every design system.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/large_parts.dart';

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => NothingApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    slideFillInset: 4,
    slideToConfirm: (label, onConfirm) =>
        NothingSlideToConfirm(label: label, onConfirm: onConfirm),
    holdToConfirm: (label, onConfirm) =>
        NothingHoldToConfirm(label: label, onConfirm: onConfirm),
    mentions: (triggers, child) =>
        NothingMentions(triggers: triggers, child: child),
    thumbnail: (images, index) =>
        NothingThumbnail(images: images, index: index),
    board: (columns, onMove, canMove, itemBuilder) => NothingBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: itemBuilder,
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) => NothingTextField(
      labelText: label,
      controller: controller,
      suggestion: suggestion,
    ),
    textArea: (label, controller, suggestion) => NothingTextField(
      labelText: label,
      controller: controller,
      minLines: 3,
      maxLines: 6,
      suggestion: suggestion,
    ),
    dataTable: (controller, detailBuilder) => NothingDataTable<String>(
      controller: controller,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40'),
      detailBuilder: detailBuilder,
      selectable: false,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        NothingMeter.parts(
          parts,
          semanticLabel: 'Storage',
          total: total,
          freeLabel: freeLabel,
          formatValue: formatValue,
          onActivePartChanged: onActivePartChanged,
        ),
  ),
  loadFonts: nothingLoadFonts,
);
