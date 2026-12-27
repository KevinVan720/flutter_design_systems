// The large parts as Comic draws them: they behave as in every design system.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => ComicApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      slideToConfirm: (label, onConfirm) =>
          ComicSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          ComicHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          ComicMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          ComicThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) => ComicBoard<String>(
        columns: columns,
        labelOf: (item) => item,
        itemBuilder: itemBuilder,
        onMove: onMove,
        canMove: canMove,
      ),
      textField: (label, controller, suggestion) => ComicTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => ComicTextField(
        labelText: label,
        controller: controller,
        suggestion: suggestion,
        maxLines: 4,
      ),
      dataTable: (controller, detailBuilder) => ComicDataTable<String>(
        controller: controller,
        cellBuilder: (context, row, column) =>
            Text(column.id == 'name' ? row : '40'),
        detailBuilder: detailBuilder,
        selectable: false,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          ComicShares(
            semanticLabel: 'Storage',
            parts: [
              for (final part in parts) ComicShare(part.label, part.value),
            ],
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: comicLoadFonts,
  );
}
