import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/sizes.dart';

/// A key in a place [box] high that is drawn [face] high, [at] from the left.
DrawnKey _key(String label, double at, {required double box, double? face}) =>
    DrawnKey(
      label,
      'Button',
      Rect.fromCenter(center: Offset(at, 100), width: 90, height: box),
      (100 - (face ?? box) / 2, 100 + (face ?? box) / 2),
      null,
      choice: false,
      grows: false,
      floats: false,
    );

List<String> _faults(List<DrawnKey> keys) => [
  ...heightFaults(DrawnPage(const [], keys, const [], const [])),
];

void main() {
  test('a pale edge that the picture shows one pixel farther is no height of '
      'its own', () {
    expect(
      _faults([
        _key('Cancel', 100, box: 46, face: 44),
        _key('Save', 200, box: 46, face: 45),
      ]),
      isEmpty,
    );
    expect(
      _faults([
        _key('Assignee', 100, box: 44, face: 42),
        _key('Project', 400, box: 44, face: 43),
      ]),
      isEmpty,
    );
  });

  test('keys of two heights are told, in a row and of one kind', () {
    for (final (one, other) in [
      (_key('Cancel', 100, box: 44), _key('Save', 200, box: 46)),
      // In places of one height, too.
      (_key('Cancel', 100, box: 48, face: 44), _key('Save', 200, box: 48)),
      (
        _key('Cancel', 100, box: 48, face: 40),
        _key('Save', 200, box: 48, face: 44),
      ),
      // One pixel apart as drawn, but not in places of one height.
      (
        _key('Cancel', 100, box: 44, face: 44),
        _key('Save', 200, box: 46, face: 45),
      ),
    ]) {
      final faults = _faults([one, other]);
      expect(faults, hasLength(2), reason: '$faults');
      expect(faults.first, startsWith('row: "Cancel" is '));
      expect(faults.last, startsWith('kind: Button with a sign is '));
    }
  });

  test('a third key of the other height is found behind one that agrees', () {
    expect(
      _faults([
        _key('One', 100, box: 46, face: 45),
        _key('Two', 400, box: 46, face: 44),
        _key('Three', 700, box: 46, face: 46),
      ]),
      hasLength(1),
    );
  });
}
