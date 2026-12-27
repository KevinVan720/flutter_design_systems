// The large parts as One draws them: they behave as in every design system.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:ui_core_test/large_parts.dart';

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => OneApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    slideToConfirm: (label, onConfirm) =>
        OneSlideToConfirm(label: label, onConfirm: onConfirm),
    holdToConfirm: (label, onConfirm) =>
        OneHoldToConfirm(label: label, onConfirm: onConfirm),
    mentions: (triggers, child) =>
        OneMentions(triggers: triggers, child: child),
    thumbnail: (images, index) => OneThumbnail(images: images, index: index),
    board: (columns, onMove, canMove, itemBuilder) => OneBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: itemBuilder,
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) => OneTextField(
      labelText: label,
      controller: controller,
      suggestion: suggestion,
    ),
    textArea: (label, controller, suggestion) => OneTextField(
      labelText: label,
      controller: controller,
      minLines: 3,
      maxLines: 6,
      suggestion: suggestion,
    ),
    dataTable: (controller, detailBuilder) => OneDataTable<String>(
      controller: controller,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40'),
      detailBuilder: detailBuilder,
      selectable: false,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        OneMeter.parts(
          parts,
          semanticLabel: 'Storage',
          total: total,
          freeLabel: freeLabel,
          formatValue: formatValue,
          onActivePartChanged: onActivePartChanged,
        ),
  ),
  loadFonts: oneLoadFonts,
);
