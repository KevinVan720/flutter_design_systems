// The large parts as Backlit draws them: they behave as in every design system.
import 'dart:io';

import 'package:backlit_ui/backlit_ui.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/large_parts.dart';

void main() => testLargeParts(
  LargeParts(
    app: (child, {required brightness, required locale}) => BacklitApp(
      brightness: brightness,
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: child,
    ),
    // Nothing fills behind its knob.
    slideFillInset: null,
    slideToConfirm: (label, onConfirm) =>
        BacklitSlideToConfirm(label: label, onConfirm: onConfirm),
    holdToConfirm: (label, onConfirm) =>
        BacklitHoldToConfirm(label: label, onConfirm: onConfirm),
    mentions: (triggers, child) =>
        BacklitMentions(triggers: triggers, child: child),
    thumbnail: (images, index) =>
        BacklitThumbnail(images: images, index: index),
    board: (columns, onMove, canMove, itemBuilder) => BacklitBoard<String>(
      columns: columns,
      labelOf: (item) => item,
      itemBuilder: itemBuilder,
      onMove: onMove,
      canMove: canMove,
    ),
    textField: (label, controller, suggestion) => BacklitTextField(
      labelText: label,
      controller: controller,
      suggestion: suggestion,
    ),
    textArea: (label, controller, suggestion) => BacklitTextField(
      labelText: label,
      controller: controller,
      minLines: 3,
      maxLines: 6,
      suggestion: suggestion,
    ),
    dataTable: (controller, detailBuilder) => BacklitDataTable<String>(
      controller: controller,
      cellBuilder: (context, row, column) =>
          Text(column.id == 'name' ? row : '40'),
      detailBuilder: detailBuilder,
      selectable: false,
    ),
    meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
        BacklitMeter.parts(
          parts,
          semanticLabel: 'Storage',
          total: total,
          freeLabel: freeLabel,
          formatValue: formatValue,
          onActivePartChanged: onActivePartChanged,
        ),
  ),
  loadFonts: () async {
    final font = await File('assets/fonts/HankenGrotesk.ttf').readAsBytes();
    await (FontLoader(
      'packages/backlit_ui/Hanken Grotesk',
    )..addFont(Future.value(ByteData.sublistView(font)))).load();
  },
);
