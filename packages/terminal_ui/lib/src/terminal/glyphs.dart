/// The characters that stand for icons.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The characters that Terminal's components show as icons, such as `✓`; it is
/// [TermThemeData.glyphs].
///
/// Give those that point somewhere as they are read from left to right.
///
/// ```dart
/// TermThemeData.dark().copyWith(
///   glyphs: const TermGlyphs(check: 'v', cross: 'x', chevronEnd: '>'),
/// )
/// ```
@immutable
class TermGlyphs with Diagnosticable {
  /// Terminal's characters, with the given ones replaced.
  const TermGlyphs({
    this.check = '✓',
    this.checkbox = 'x',
    this.checkboxMixed = '-',
    this.cross = '✗',
    this.close = '×',
    this.more = '…',
    this.dropdown = '▾',
    this.expanded = '▾',
    this.collapsed = '▸',
    this.collapsedRtl = '◂',
    this.chevronStart = '‹',
    this.chevronEnd = '›',
    this.back = '←',
    this.forward = '→',
    this.up = '↑',
    this.down = '↓',
    this.sortAscending = '↑',
    this.sortDescending = '↓',
    this.filled = '●',
    this.hollow = '○',
    this.dot = '·',
    this.info = 'i',
    this.warning = '!',
  });

  /// Terminal's characters.
  static const TermGlyphs standard = TermGlyphs();

  /// Done or chosen.
  final String check;

  /// The mark of a checked checkbox.
  final String checkbox;

  /// The mark of a partly checked checkbox.
  final String checkboxMixed;

  /// Failed or wrong.
  final String cross;

  /// To remove something, such as a tag.
  final String close;

  /// That something is left out, such as pages between two others.
  final String more;

  /// That a control opens a list.
  final String dropdown;

  /// A section or a row of a tree that is open.
  final String expanded;

  /// A section or a row of a tree that is closed.
  final String collapsed;

  /// [collapsed] from right to left.
  final String collapsedRtl;

  /// To the previous page or month.
  final String chevronStart;

  /// To the next page or month, and for what opens a submenu.
  final String chevronEnd;

  /// To the previous screen, in a top bar.
  final String back;

  /// [back] from right to left.
  final String forward;

  /// Up.
  final String up;

  /// Down.
  final String down;

  /// A column sorted from the least value.
  final String sortAscending;

  /// A column sorted from the greatest value.
  final String sortDescending;

  /// The current step or page.
  final String filled;

  /// A step that is still to come, or another page.
  final String hollow;

  /// A message without a special meaning.
  final String dot;

  /// Information.
  final String info;

  /// A warning.
  final String warning;

  /// A copy with the given values replaced.
  TermGlyphs copyWith({
    String? check,
    String? checkbox,
    String? checkboxMixed,
    String? cross,
    String? close,
    String? more,
    String? dropdown,
    String? expanded,
    String? collapsed,
    String? collapsedRtl,
    String? chevronStart,
    String? chevronEnd,
    String? back,
    String? forward,
    String? up,
    String? down,
    String? sortAscending,
    String? sortDescending,
    String? filled,
    String? hollow,
    String? dot,
    String? info,
    String? warning,
  }) => TermGlyphs(
    check: check ?? this.check,
    checkbox: checkbox ?? this.checkbox,
    checkboxMixed: checkboxMixed ?? this.checkboxMixed,
    cross: cross ?? this.cross,
    close: close ?? this.close,
    more: more ?? this.more,
    dropdown: dropdown ?? this.dropdown,
    expanded: expanded ?? this.expanded,
    collapsed: collapsed ?? this.collapsed,
    collapsedRtl: collapsedRtl ?? this.collapsedRtl,
    chevronStart: chevronStart ?? this.chevronStart,
    chevronEnd: chevronEnd ?? this.chevronEnd,
    back: back ?? this.back,
    forward: forward ?? this.forward,
    up: up ?? this.up,
    down: down ?? this.down,
    sortAscending: sortAscending ?? this.sortAscending,
    sortDescending: sortDescending ?? this.sortDescending,
    filled: filled ?? this.filled,
    hollow: hollow ?? this.hollow,
    dot: dot ?? this.dot,
    info: info ?? this.info,
    warning: warning ?? this.warning,
  );

  /// The same characters as [RawGlyphs], for a component made with ui_core.
  RawGlyphs raw({TextStyle? style}) => RawGlyphs.text({
    RawGlyph.back: back,
    RawGlyph.forward: forward,
    RawGlyph.close: close,
    RawGlyph.more: more,
    RawGlyph.expand: expanded,
    RawGlyph.dropdown: dropdown,
    RawGlyph.chevronStart: chevronStart,
    RawGlyph.chevronEnd: chevronEnd,
    RawGlyph.check: check,
    RawGlyph.sortAscending: sortAscending,
    RawGlyph.sortDescending: sortDescending,
    RawGlyph.info: info,
    RawGlyph.success: check,
    RawGlyph.warning: warning,
    RawGlyph.error: cross,
  }, style: style);

  List<String> get _all => [
    check,
    checkbox,
    checkboxMixed,
    cross,
    close,
    more,
    dropdown,
    expanded,
    collapsed,
    collapsedRtl,
    chevronStart,
    chevronEnd,
    back,
    forward,
    up,
    down,
    sortAscending,
    sortDescending,
    filled,
    hollow,
    dot,
    info,
    warning,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TermGlyphs && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = standard;
    properties
      ..add(StringProperty('check', check, defaultValue: d.check))
      ..add(StringProperty('checkbox', checkbox, defaultValue: d.checkbox))
      ..add(
        StringProperty(
          'checkboxMixed',
          checkboxMixed,
          defaultValue: d.checkboxMixed,
        ),
      )
      ..add(StringProperty('cross', cross, defaultValue: d.cross))
      ..add(StringProperty('close', close, defaultValue: d.close))
      ..add(StringProperty('more', more, defaultValue: d.more))
      ..add(StringProperty('dropdown', dropdown, defaultValue: d.dropdown))
      ..add(StringProperty('expanded', expanded, defaultValue: d.expanded))
      ..add(StringProperty('collapsed', collapsed, defaultValue: d.collapsed))
      ..add(
        StringProperty(
          'collapsedRtl',
          collapsedRtl,
          defaultValue: d.collapsedRtl,
        ),
      )
      ..add(
        StringProperty(
          'chevronStart',
          chevronStart,
          defaultValue: d.chevronStart,
        ),
      )
      ..add(
        StringProperty('chevronEnd', chevronEnd, defaultValue: d.chevronEnd),
      )
      ..add(StringProperty('back', back, defaultValue: d.back))
      ..add(StringProperty('forward', forward, defaultValue: d.forward))
      ..add(StringProperty('up', up, defaultValue: d.up))
      ..add(StringProperty('down', down, defaultValue: d.down))
      ..add(
        StringProperty(
          'sortAscending',
          sortAscending,
          defaultValue: d.sortAscending,
        ),
      )
      ..add(
        StringProperty(
          'sortDescending',
          sortDescending,
          defaultValue: d.sortDescending,
        ),
      )
      ..add(StringProperty('filled', filled, defaultValue: d.filled))
      ..add(StringProperty('hollow', hollow, defaultValue: d.hollow))
      ..add(StringProperty('dot', dot, defaultValue: d.dot))
      ..add(StringProperty('info', info, defaultValue: d.info))
      ..add(StringProperty('warning', warning, defaultValue: d.warning));
  }
}
