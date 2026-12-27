// The large parts as Pixel draws them: they behave as in every design system.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

// Pixel's theme spends the reader's text size: below it there is none left. The
// tests set it round the part once more, which no app does.
Widget _part(Widget child) => MediaQuery.withNoTextScaling(child: child);

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => PixelApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    slideToConfirm: (label, onConfirm) =>
        _part(PixelSlideToConfirm(label: label, onConfirm: onConfirm)),
    holdToConfirm: (label, onConfirm) =>
        _part(PixelHoldToConfirm(label: label, onConfirm: onConfirm)),
    mentions: (triggers, child) =>
        _part(PixelMentions(triggers: triggers, child: child)),
    thumbnail: (images, index) =>
        _part(PixelThumbnail(images: images, index: index)),
    board: (columns, onMove, canMove, itemBuilder) => _part(
      PixelBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
    ),
    textField: (label, controller, suggestion) => _part(
      PixelTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
    ),
    textArea: (label, controller, suggestion) => _part(
      PixelTextField(
        labelText: label,
        controller: controller,
        minLines: 3,
        maxLines: 6,
        suggestion: suggestion,
      ),
    ),
    dataTable: (controller, detailBuilder) => _part(
      PixelDataTable<String>(
        controller: controller,
        cellBuilder: (context, row, column) =>
            Text(column.id == 'name' ? row : '40'),
        detailBuilder: detailBuilder,
        selectable: false,
      ),
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) => _part(
      PixelMeter.parts(
        parts,
        semanticLabel: 'Storage',
        total: total,
        freeLabel: freeLabel,
        formatValue: formatValue,
        onActivePartChanged: onActivePartChanged,
      ),
    ),
  ),
  loadFonts: pixelLoadFonts,
);
