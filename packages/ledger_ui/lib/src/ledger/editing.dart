/// What a text field shows while text is selected: the menu, the handles and the magnifier.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'parts/corners.dart';
import 'parts/option_paper.dart';
import 'theme.dart';
import 'parts/end_glyph.dart';

/// The menu for selected text, with Cut, Copy, Paste and what else the platform offers.
///
/// A Ledger field has it already; use it for a field of your own.
///
/// ```dart
/// RawTextField(contextMenuBuilder: LedgerTextContextMenu.editable)
/// ```
class LedgerTextContextMenu extends StatelessWidget {
  /// A menu with [buttonItems] at [anchors].
  const LedgerTextContextMenu({
    super.key,
    required this.anchors,
    required this.buttonItems,
  });

  /// Where the selected text is; the menu is above it, or below it if there is no room.
  final TextSelectionToolbarAnchors anchors;

  /// The commands of the menu.
  final List<ContextMenuButtonItem> buttonItems;

  /// The menu for a field's `contextMenuBuilder`.
  static Widget editable(
    BuildContext context,
    EditableTextState editableTextState,
  ) => LedgerTextContextMenu(
    anchors: editableTextState.contextMenuAnchors,
    buttonItems: editableTextState.contextMenuButtonItems,
  );

  @override
  Widget build(BuildContext context) => RawTextSelectionMenu(
    anchors: anchors,
    buttonItems: buttonItems,
    builder: _menu,
  );

  Widget _menu(BuildContext context, RawTextSelectionMenuDetails menu) {
    final t = context.ledgerTheme;
    final bar = menu.layout == RawTextSelectionMenuLayout.bar;
    final entries = <Widget>[
      for (final item in menu.items)
        RawButton(
          onPressed: item.onPressed,
          mouseCursor: SystemMouseCursors.basic,
          semanticLabel: item.label,
          excludeSemantics: true,
          builder: (context, states, child) => Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s16),
            alignment: AlignmentDirectional.centerStart,
            child: LedgerOptionLabel(
              Text(item.label),
              states: states,
              style: t.rowTitle,
            ),
          ),
        ),
    ];
    final Widget items = bar
        // One line of words on a phone, each as wide as its words; what doesn't
        // fit goes to further pages, turned by a chevron at the bar's ends.
        ? RawTextSelectionMenuBar(
            previousBuilder: (context, onPressed) =>
                _turn(context, onPressed, forward: false),
            nextBuilder: (context, onPressed) =>
                _turn(context, onPressed, forward: true),
            children: [
              for (final entry in entries) IntrinsicWidth(child: entry),
            ],
          )
        : ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 168, maxWidth: 320),
            child: IntrinsicWidth(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: entries,
              ),
            ),
          );
    return DecoratedBox(
      decoration: RawBoxDecoration(
        color: t.surface,
        borderRadius: ledgerStep(t, RawCorner.medium),
        boxShadow: t.menuShadow,
      ),
      child: Padding(
        padding: bar
            ? const EdgeInsets.symmetric(horizontal: LedgerSpacing.s4)
            : const EdgeInsets.symmetric(vertical: LedgerSpacing.s4),
        child: items,
      ),
    );
  }

  // A turn of the bar's page, at its start or its end: a row as the menu's,
  // reading a chevron toward the page it shows.
  static Widget _turn(
    BuildContext context,
    VoidCallback onPressed, {
    required bool forward,
  }) {
    final words = RawWidgetsLocalizations.of(context);
    final name = forward ? words.nextPageTooltip : words.previousPageTooltip;
    return IntrinsicWidth(
      child: RawButton(
        onPressed: onPressed,
        mouseCursor: SystemMouseCursors.basic,
        semanticLabel: name,
        excludeSemantics: true,
        builder: (context, states, child) => Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: LedgerSpacing.s12),
          alignment: Alignment.center,
          child: LedgerOptionLabel(
            _chevron(forward),
            states: states,
            style: context.ledgerTheme.rowTitle,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextSelectionToolbarAnchors>('anchors', anchors),
      )
      ..add(IntProperty('buttonItems', buttonItems.length));
  }
}

/// The handles at the ends of selected text, on Android and iOS.
///
/// A Ledger field has them already; use them for a field of your own.
///
/// ```dart
/// RawTextField(selectionControls: LedgerTextSelectionControls.of(defaultTargetPlatform))
/// ```
abstract final class LedgerTextSelectionControls {
  /// The handles for [platform]; a desktop has none.
  static TextSelectionControls of(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android || TargetPlatform.fuchsia => _hanging,
        TargetPlatform.iOS => _bars,
        TargetPlatform.macOS ||
        TargetPlatform.linux ||
        TargetPlatform.windows => RawTextSelectionControls.platform(platform),
      };
}

// A finger's reach round the dot: its box.
const double _reach = 22;
// The dot's size and the stem over it.
const double _knob = 12;
const double _stem = 6;

final RawTextSelectionControls _hanging = RawTextSelectionControls(
  handleSize: (lineHeight) => const Size(_reach, _stem + _knob + 2),
  handleAnchor: (type, lineHeight) => const Offset(_reach / 2, 0),
  handleBuilder: (context, type, lineHeight) => CustomPaint(
    painter: _Handle(theme: context.ledgerTheme, knobAtTop: false),
  ),
);

Size _barSize(double lineHeight) => Size(_reach, lineHeight + _knob + 2);

final RawTextSelectionControls _bars = _UntappedHandles(
  handleSize: _barSize,
  handleAnchor: (type, lineHeight) {
    final size = _barSize(lineHeight);
    return switch (type) {
      // The start's dot is over the line; its anchor at the line's bottom.
      TextSelectionHandleType.left => Offset(size.width / 2, size.height),
      // The end's is turned over, its dot under the line.
      TextSelectionHandleType.right => Offset(
        size.width / 2,
        size.height - (_knob + 2),
      ),
      TextSelectionHandleType.collapsed => Offset(
        size.width / 2,
        lineHeight + (size.height - lineHeight) / 2,
      ),
    };
  },
  handleBuilder: (context, type, lineHeight) {
    final Widget bar = CustomPaint(
      painter: _Handle(theme: context.ledgerTheme, knobAtTop: true),
    );
    return switch (type) {
      TextSelectionHandleType.left => bar,
      TextSelectionHandleType.right => RotatedBox(quarterTurns: 2, child: bar),
      // An empty box, so the caret can still be dragged.
      TextSelectionHandleType.collapsed => const SizedBox.expand(),
    };
  },
);

// A dot on a stem, in the theme's accent ink: the stem, then the dot.
class _Handle extends CustomPainter {
  const _Handle({required this.theme, required this.knobAtTop});

  final LedgerThemeData theme;
  final bool knobAtTop;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.width / 2;
    final centre = Offset(
      mid,
      knobAtTop ? _knob / 2 + 1 : size.height - _knob / 2 - 1,
    );
    final knob = Rect.fromCenter(center: centre, width: _knob, height: _knob);
    final stemFrom = Offset(mid, knobAtTop ? centre.dy : 0);
    final stemTo = Offset(mid, knobAtTop ? size.height : centre.dy);
    final ink = Paint()..color = theme.accent;
    canvas
      ..drawLine(stemFrom, stemTo, ink..strokeWidth = 1.5)
      ..drawCircle(knob.center, knob.width / 2, ink);
  }

  @override
  bool shouldRepaint(_Handle old) =>
      old.theme != theme || old.knobAtTop != knobAtTop;
}

// iOS's handles take a drag, not a tap. There a drag that starts in the
// overlay's padding round a handle goes to the field, whose own drag wins
// the arena, so a selection's handle stands in a box at least Material's 48
// by 48 ([RawTapTargets.material]), its mark drawn at the centre, and the
// whole box takes the finger. The caret's handle keeps a
// finger only on its mark: Flutter lets it win a drag anyway, and a wider
// one would take the taps meant for the text round the caret.
class _UntappedHandles extends RawTextSelectionControls {
  _UntappedHandles({
    required super.handleBuilder,
    required super.handleSize,
    super.handleAnchor,
  });

  @override
  Size getHandleSize(double textLineHeight) {
    final mark = handleSize(textLineHeight);
    return Size(
      math.max(mark.width, RawTapTargets.material.touch.width),
      math.max(mark.height, RawTapTargets.material.touch.height),
    );
  }

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) {
    final mark = handleSize(textLineHeight);
    final box = getHandleSize(textLineHeight);
    return super.getHandleAnchor(type, textLineHeight) +
        Offset((box.width - mark.width) / 2, (box.height - mark.height) / 2);
  }

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) {
    final Widget box = SizedBox.fromSize(
      size: getHandleSize(textLineHeight),
      child: Center(
        child: SizedBox.fromSize(
          size: handleSize(textLineHeight),
          child: handleBuilder(context, type, textLineHeight),
        ),
      ),
    );
    if (type == TextSelectionHandleType.collapsed) return box;
    return Listener(behavior: HitTestBehavior.opaque, child: box);
  }
}

/// The magnifier over the text while a finger moves in it, on Android and iOS.
///
/// A Ledger field has it already; use it for a field of your own.
///
/// ```dart
/// RawTextField(magnifierConfiguration: LedgerTextMagnifier.configuration)
/// ```
abstract final class LedgerTextMagnifier {
  /// The magnifier for a field's `magnifierConfiguration`; a desktop has none.
  static final TextMagnifierConfiguration configuration =
      TextMagnifierConfiguration(
        magnifierBuilder: (context, controller, magnifierInfo) {
          switch (RawPlatformScope.of(context)) {
            case TargetPlatform.android ||
                TargetPlatform.fuchsia ||
                TargetPlatform.iOS:
              final t = context.ledgerTheme;
              return RawTextMagnifier(
                magnifierInfo: magnifierInfo,
                controller: controller,
                decoration: MagnifierDecoration(
                  shape: RoundedRectangleBorder(
                    borderRadius: ledgerStep(t, RawCorner.medium),
                    side: BorderSide(color: t.borderStrong),
                  ),
                  // Outside the lens only: a shade inside would darken what it
                  // shows.
                  shadows: [
                    for (final s in t.menuShadow)
                      BoxShadow(
                        color: s.color,
                        offset: s.offset,
                        blurRadius: s.blurRadius,
                        spreadRadius: s.spreadRadius,
                        blurStyle: BlurStyle.outer,
                      ),
                  ],
                ),
              );
            case TargetPlatform.macOS ||
                TargetPlatform.linux ||
                TargetPlatform.windows:
              return null;
          }
        },
      );
}

// A bar's page turn: the chevron toward the page it shows, in the row's text
// colour and a little over its text's size.
Widget _chevron(bool forward) => Builder(
  builder: (context) {
    final text = DefaultTextStyle.of(context).style;
    return LedgerRoleGlyph(
      forward ? RawGlyph.chevronEnd : RawGlyph.chevronStart,
      forward ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
      size: (text.fontSize ?? 14) + 4,
      color: text.color,
    );
  },
);
