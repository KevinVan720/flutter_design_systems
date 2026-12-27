// The large parts as Ant Design draws them: they behave as in every design
// system.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/large_parts.dart';

import 'support.dart';

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => AntApp(
      theme: brightness == Brightness.dark
          ? AntThemeData.dark()
          : AntThemeData.light(),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    slideToConfirm: (label, onConfirm) =>
        AntSlideToConfirm(label: label, onConfirm: onConfirm),
    holdToConfirm: (label, onConfirm) =>
        AntHoldToConfirm(label: label, onConfirm: onConfirm),
    mentions: (triggers, child) =>
        AntMentions(triggers: triggers, child: child),
    board: (columns, onMove, canMove, itemBuilder) => AntBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: itemBuilder,
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) => AntInput(
      labelText: label,
      controller: controller,
      suggestion: suggestion,
    ),
    textArea: (label, controller, suggestion) => AntInput(
      labelText: label,
      controller: controller,
      minLines: 3,
      maxLines: 6,
      suggestion: suggestion,
    ),
    composer: (controller, suggestion) => AntSender(
      controller: controller,
      suggestion: suggestion,
      sendLabel: 'Send',
      onSubmitted: (_) {},
    ),
    dataTable: (controller, detailBuilder) => AntDataTable<String>(
      controller: controller,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40'),
      detailBuilder: detailBuilder,
      selectable: false,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        AntMeter(
          parts,
          semanticLabel: 'Storage',
          total: total,
          freeLabel: freeLabel,
          formatValue: formatValue,
          onActivePartChanged: onActivePartChanged,
        ),
  ),
  loadFonts: loadFonts,
);
