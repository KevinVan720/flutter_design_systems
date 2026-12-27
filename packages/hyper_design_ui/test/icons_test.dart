// An icon joined from several paths keeps each of them in its place.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:hyper_design_ui/src/icons/icons.dart' show hyperIconPath;

void main() {
  final source = File('lib/src/icons/icons.dart').readAsStringSync();
  final icons = {
    for (final icon in RegExp(
      r"static const (\w+) =\s*HyperIconData\(((?:\s*'[^']*')+)([^;]*);",
    ).allMatches(source))
      icon[1]!: (
        path: RegExp("'([^']*)'")
            .allMatches(icon[2]!)
            .map((part) => part[1])
            .join(),
        size: RegExp(r'Size\((\d+), (\d+)\)').firstMatch(icon[3]!),
      ),
  };

  test('every icon is looked at', () {
    expect(icons.length, RegExp('static const').allMatches(source).length);
  });

  test('each part of an icon starts at a place of its own', () {
    for (final MapEntry(key: name, value: icon) in icons.entries) {
      // A relative move counts from the end of the part before it.
      expect(icon.path, isNot(contains('m')), reason: name);
    }
  });

  test('each icon lies in its box', () {
    for (final MapEntry(key: name, value: icon) in icons.entries) {
      final size = switch (icon.size) {
        final given? => Size(double.parse(given[1]!), double.parse(given[2]!)),
        _ => const Size(24, 24),
      };
      final box = (Offset.zero & size).inflate(0.01);
      final path = hyperIconPath(HyperIconData(icon.path, box: size));
      for (final part in path.computeMetrics()) {
        for (var i = 0; i <= 60; i++) {
          final at = part.getTangentForOffset(part.length * i / 60)?.position;
          if (at == null) continue;
          expect(box.contains(at), isTrue, reason: '$name at $at');
        }
      }
    }
  });
}
