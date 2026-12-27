// The large parts as Streamline draws them: they behave as in every design system.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => StreamlineApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    slideToConfirm: (label, onConfirm) =>
        StreamlineSlideToConfirm(label: label, onConfirm: onConfirm),
    holdToConfirm: (label, onConfirm) =>
        StreamlineHoldToConfirm(label: label, onConfirm: onConfirm),
    mentions: (triggers, child) =>
        StreamlineMentions(triggers: triggers, child: child),
    thumbnail: (images, index) =>
        StreamlineThumbnail(images: images, index: index),
    board: (columns, onMove, canMove, itemBuilder) => StreamlineBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: itemBuilder,
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) => StreamlineTextField(
      label: label,
      controller: controller,
      suggestion: suggestion,
    ),
    textArea: (label, controller, suggestion) => StreamlineTextField(
      label: label,
      controller: controller,
      minLines: 3,
      maxLines: 6,
      suggestion: suggestion,
    ),
    dataTable: (controller, detailBuilder) => StreamlineDataTable<String>(
      controller: controller,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40'),
      detailBuilder: detailBuilder,
      selectable: false,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        StreamlineMeter.parts(
          parts,
          semanticLabel: 'Storage',
          total: total,
          freeLabel: freeLabel,
          formatValue: formatValue,
          onActivePartChanged: onActivePartChanged,
        ),
  ),
  loadFonts: streamlineLoadFonts,
);
