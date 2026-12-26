import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => FrostedApp(
      debugShowCheckedModeBanner: false,
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      home: FrostedScaffold(
        scroll: false,
        padding: EdgeInsets.zero,
        body: child,
      ),
    ),
    slideToConfirm: (label, onConfirm) =>
        FrostedSlideToConfirm(label: label, onConfirm: onConfirm),
    holdToConfirm: (label, onConfirm) =>
        FrostedHoldToConfirm(label: label, onConfirm: onConfirm),
    mentions: (triggers, child) =>
        FrostedMentions(triggers: triggers, child: child),
    thumbnail: (images, index) =>
        FrostedThumbnail(images: images, index: index),
    board: (columns, onMove, canMove) => FrostedBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: (context, item) => Text(item),
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) => FrostedTextField(
      labelText: label,
      controller: controller,
      suggestion: suggestion,
    ),
    textArea: (label, controller, suggestion) => FrostedTextArea(
      labelText: label,
      controller: controller,
      suggestion: suggestion,
    ),
    composer: (controller, suggestion) =>
        FrostedComposer(controller: controller, suggestion: suggestion),
    dataTable: (controller, detailBuilder) => FrostedDataTable<String>(
      controller: controller,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40'),
      detailBuilder: detailBuilder,
      selectable: false,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        Builder(
          builder: (context) {
            final hues = FrostedTheme.of(context).hues;
            final colours = [hues.periwinkle, hues.orchid, hues.mint];
            final used = parts.fold<double>(0, (sum, p) => sum + p.value);
            return FrostedTrack(
              label: 'Storage',
              size: FrostedTrackSize.small,
              legend: true,
              formatValue: formatValue,
              onActiveBandChanged: onActivePartChanged,
              bands: [
                for (final (i, part) in parts.indexed)
                  FrostedBand(part.value, hue: colours[i], name: part.label),
                FrostedBand(
                  total - used,
                  variant: FrostedBandVariant.left,
                  name: freeLabel,
                ),
              ],
            );
          },
        ),
  ),
  loadFonts: frostedLoadFonts,
);
