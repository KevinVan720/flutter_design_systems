/// Keys of the keyboard.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../theme.dart';
import '../../style.dart';
import '../../parts/styled.dart';

/// The keys of a shortcut, as a picture of each.
///
/// ```dart
/// LedgerKbd(const ['⌘', 'K'], semanticLabel: 'Command K')
/// ```
///
/// ```dart
/// LedgerKbd.shortcut(const SingleActivator(LogicalKeyboardKey.keyK, meta: true))
/// ```
class LedgerKbd extends StatelessWidget {
  /// The keys named in [keys].
  const LedgerKbd(this.keys, {this.semanticLabel, this.style, super.key})
    : shortcut = null;

  /// The keys of [shortcut], as the platform names them: ⌘ K on macOS and iOS, Ctrl K elsewhere.
  const LedgerKbd.shortcut(
    MenuSerializableShortcut this.shortcut, {
    this.semanticLabel,
    this.style,
    super.key,
  }) : keys = const [];

  /// The names of the keys; empty with a [shortcut].
  final List<String> keys;

  /// The shortcut, in place of [keys].
  final MenuSerializableShortcut? shortcut;

  /// The name for a screen reader; null reads the keys. Give one when [keys] has signs such as ⌘.
  final String? semanticLabel;

  /// Its style, over [LedgerComponentThemes.kbd].
  ///
  /// Doesn't use `overlayColor` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'shortcut',
          shortcut,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.kbd], const {});
    final corners = ledgerRadius(t, so, RawCorner.small);
    final words = t.meta.medium.sized(_words).line(_line).tracked(_track);
    final shortcut = this.shortcut;
    final marks = shortcut == null ? keys : rawShortcutKeys(context, shortcut);
    return Semantics(
      label:
          semanticLabel ??
          (shortcut == null
              ? keys.join(' ')
              : rawShortcutLabel(context, shortcut, appleSymbols: false)),
      child: ExcludeSemantics(
        child: Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final k in marks)
              // The key's edge: the ink showing under its ringed face.
              DecoratedBox(
                decoration: RawBoxDecoration(
                  color: t.textSecondary,
                  borderRadius: corners,
                  boxShadow: so.lift(null),
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: _edge - _rule),
                  constraints: so.sized(
                    const BoxConstraints(
                      minWidth: _least,
                      minHeight: _least - _edge + _rule,
                    ),
                  ),
                  padding:
                      so.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(horizontal: _pad),
                  decoration: BoxDecoration(
                    color: so.backgroundColor ?? t.surface,
                    borderRadius: corners,
                    border: Border.fromBorderSide(
                      so.side ??
                          BorderSide(
                            color: so.sideColor ?? t.border,
                            width: _rule,
                          ),
                    ),
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: ledgerCapCenter(
                      words,
                      Text(
                        k.toUpperCase(),
                        softWrap: false,
                        style: so.textStyleIn(
                          words,
                          so.foregroundColor ?? t.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // A key 22 square at least, 6 at its ends, its words 500 11/16 tracked
  // .04 in the mono; its edge a 2 rule; keys 4 apart.
  static const double _least = 22;
  static const double _pad = LedgerSpacing.s6;
  static const double _words = 11;
  static const double _line = 16;
  static const double _track = .04;
  static const double _edge = 2;
  static const double _rule = 1;
  static const double _gap = LedgerSpacing.s4;
}
