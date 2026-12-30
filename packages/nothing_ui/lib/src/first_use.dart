import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawBackdropBlur, RawBackdropScope, RawBackdropSurface;

import 'icons/icons.dart';
import 'parts/button.dart';
import 'parts/card.dart';
import 'parts/choices.dart';
import 'parts/common.dart';
import 'parts/navigation.dart';
import 'parts/opening.dart';
import 'parts/select.dart';
import 'surface/face.dart';
import 'surface/surface.dart';
import 'theme/theme.dart';

// Not exported.

/// What the web draws once ahead, unseen: what a scroll of an app's first page
/// needs, then a menu and a dialog. Without it they would be late.
///
/// Each brings one new kind for the graphics card, so that none makes the page
/// wait for several at once.
final List<WidgetBuilder> nothingDrawnAhead = [
  (_) => const _Page(),
  (_) => const _Page(bars: true),
  (_) => const _Page(over: _Menu()),
  (_) => const _Page(over: _Dialog()),
];

// A page of its own, with cards that a scroll has left between two pixels, and on it
// its two [bars].
class _Page extends StatelessWidget {
  const _Page({this.bars = false, this.over});

  final bool bars;

  // What has opened over it.
  final Widget? over;

  @override
  Widget build(BuildContext context) {
    final c = NothingTheme.of(context).colors;
    return RawBackdropScope(
      color: c.page,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 24.4, 12, 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [_Card(), _Card()],
            ),
          ),
          if (bars) ...[
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: 72,
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [c.page, c.page, c.page.withValues(alpha: 0)],
                      stops: const [0, 0.78, 1],
                    ),
                  ),
                ),
              ),
            ),
            // Between two pixels, as it leaves.
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 22.4),
                child: RawBackdropSurface(
                  child: RawBackdropBlur(
                    sigma: nothingBarBlur,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(31.5),
                    ),
                    child: NothingSurface(
                      face: NothingFace(
                        fill: c.glass,
                        line: c.ink.withValues(alpha: 0.04),
                        radius: 31.5,
                      ),
                      child: const SizedBox(
                        width: 280,
                        height: 63,
                        child: Center(child: _icon),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          ?over,
        ],
      ),
    );
  }
}

// A card with words, an icon, a box to tick and two buttons.
class _Card extends StatelessWidget {
  const _Card();

  @override
  Widget build(BuildContext context) => const NothingCard(
    child: Row(
      spacing: 8,
      children: [
        _icon,
        NothingCheckbox(value: false, onChanged: _choose),
        Expanded(child: Text('08')),
        NothingButton.primary(onPressed: _nothing, child: Text('08')),
        NothingButton(onPressed: _nothing, child: Text('08')),
      ],
    ),
  );
}

void _nothing() {}

void _choose(bool? _) {}

const _icon = NothingIcon(NothingIcons.back);

// A menu half open, with two rows, one under a finger.
class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) => const Align(
    alignment: Alignment.topRight,
    child: Padding(
      padding: EdgeInsets.fromLTRB(0, 64, 20, 0),
      child: SizedBox(
        width: 220,
        child: NothingMenuPanel(
          animation: AlwaysStoppedAnimation(0.5),
          alignment: Alignment.topRight,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NothingMenuRow(leading: _icon, label: Text('08')),
              NothingMenuRow(
                leading: _icon,
                label: Text('08'),
                states: {WidgetState.pressed},
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

// A dialog half there over a dimmed page.
class _Dialog extends StatelessWidget {
  const _Dialog();

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, const [], const {});
    return ColoredBox(
      color: part.colors.scrim,
      child: Center(
        child: NothingOpening(
          part: part,
          animation: const AlwaysStoppedAnimation(0.5),
          from: 1.1,
          face: NothingFace(
            fill: part.colors.card,
            radius: part.corners.dialog,
          ),
          child: SizedBox(
            width: 320,
            height: 180,
            child: Text('A', style: part.type.headline),
          ),
        ),
      ),
    );
  }
}
