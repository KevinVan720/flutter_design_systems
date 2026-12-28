// The large parts as Northern Lights draws them: they behave as in every design system.
import 'dart:io';

import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:flutter/services.dart';
import 'package:ui_core_test/large_parts.dart';

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => AuroraApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    // Nothing fills behind its knob.
    slideFillInset: null,
    slideToConfirm: (label, onConfirm) =>
        AuroraSlideToConfirm(label: label, onConfirm: onConfirm),
    holdToConfirm: (label, onConfirm) =>
        AuroraHoldToConfirm(label: label, onConfirm: onConfirm),
    mentions: (triggers, child) =>
        AuroraMentions(triggers: triggers, child: child),
    thumbnail: (images, index) => AuroraThumbnail(images: images, index: index),
    board: (columns, onMove, canMove, itemBuilder) => AuroraBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: itemBuilder,
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) => AuroraTextField(
      labelText: label,
      controller: controller,
      suggestion: suggestion,
    ),
    textArea: (label, controller, suggestion) => AuroraTextField(
      labelText: label,
      controller: controller,
      minLines: 3,
      maxLines: 6,
      suggestion: suggestion,
    ),
    dataTable: (controller, detailBuilder) => AuroraDataTable<String>(
      controller: controller,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40'),
      detailBuilder: detailBuilder,
      selectable: false,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        AuroraMeter.parts(
          parts,
          semanticLabel: 'Storage',
          total: total,
          freeLabel: freeLabel,
          formatValue: formatValue,
          onActivePartChanged: onActivePartChanged,
        ),
  ),
  loadFonts: () async {
    final font = await File('assets/fonts/AlbertSans.ttf').readAsBytes();
    await (FontLoader(
      'packages/northern_lights_ui/Albert Sans',
    )..addFont(Future.value(ByteData.sublistView(font)))).load();
  },
);
