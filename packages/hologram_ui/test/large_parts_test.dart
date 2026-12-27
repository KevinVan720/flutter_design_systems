// The large parts as Hologram draws them: they behave as in every design system.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => HologramApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    slideToConfirm: (label, onConfirm) =>
        HologramSlideToConfirm(label: label, onConfirm: onConfirm),
    holdToConfirm: (label, onConfirm) =>
        HologramHoldToConfirm(label: label, onConfirm: onConfirm),
    mentions: (triggers, child) =>
        HologramMentions(triggers: triggers, child: child),
    thumbnail: (images, index) =>
        HologramThumbnail(images: images, index: index),
    board: (columns, onMove, canMove, itemBuilder) => HologramBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: itemBuilder,
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) => HologramTextField(
      labelText: label,
      controller: controller,
      suggestion: suggestion,
    ),
    textArea: (label, controller, suggestion) => HologramTextField(
      labelText: label,
      controller: controller,
      minLines: 3,
      maxLines: 6,
      suggestion: suggestion,
    ),
    dataTable: (controller, detailBuilder) => HologramDataTable<String>(
      controller: controller,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40'),
      detailBuilder: detailBuilder,
      selectable: false,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        HologramMeter.parts(
          parts,
          semanticLabel: 'Storage',
          total: total,
          freeLabel: freeLabel,
          formatValue: formatValue,
          onActivePartChanged: onActivePartChanged,
        ),
  ),
  loadFonts: hologramLoadFonts,
);
