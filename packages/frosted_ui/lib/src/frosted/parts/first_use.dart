import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawBackdropBlur, RawBackdropScope, RawDrawAhead;

import '../components/avatar/avatar.dart';
import '../components/button/button.dart';
import '../components/structure/structure.dart';
import '../components/controls/controls.dart';
import '../components/glass.dart';
import '../components/icon-button/round_button.dart';
import '../theme.dart';
import 'face.dart';

// Not exported.

/// Draws each kind of glass once, too faint to be seen, after the first
/// picture stands: on the web the first swipe, the first sheet and the first
/// change of page don't wait for it then.
class FrostedFirstUse extends StatelessWidget {
  /// Draws them over [child].
  const FrostedFirstUse({super.key, required this.child});

  /// The app.
  final Widget child;

  /// Whether it does, as [RawDrawAhead.enabled]. A test may say so.
  static bool isOn = kIsWeb && !kDebugMode;

  // One kind in each, so that no frame has many programs. What is on a card may be
  // cut by its corners, and by those and the edge of the page at once while it
  // scrolls: the web has a program for each.
  static const List<Widget> _things = [
    Text('08'),
    FrostedAvatar('8'),
    _Part(_Kind.ink),
    _Part(_Kind.glass),
    _Part(_Kind.disc),
    _Part(_Kind.toggle),
    _Part(_Kind.faint),
  ];

  // The plainest first: a phone may need a tenth of a second for each program, and
  // a finger that comes down in between waits for the frame it is in.
  static final List<Widget> _layered = [
    const _Scene(over: _nothing),
    const _Scene(child: _nothing),
    for (final oval in [false, true]) ...[
      _Scene(oval: oval, over: _nothing, child: const _OnCard(_nothing)),
      _Scene(oval: oval, child: const _OnCard(_nothing)),
      _Scene(oval: oval, child: const _OnCard(_nothing, cut: true)),
    ],
    for (final thing in _things)
      for (final oval in [false, true]) ...[
        _Scene(
          oval: oval,
          over: _nothing,
          child: Center(child: thing),
        ),
        _Scene(
          oval: oval,
          child: Center(child: thing),
        ),
        _Scene(oval: oval, child: _OnCard(thing)),
        _Scene(oval: oval, child: _OnCard(thing, cut: true)),
      ],
    const _Scene(over: _Glass(FrostedMaterial.well, round: 14)),
    // The wider a blur, the longer its program: a sheet's grows as it comes in.
    for (final formed in [1.0, .6, .35, .2, .1, .05])
      _Scene(over: _Glass(FrostedMaterial.slab, round: 24, formed: formed)),
    for (final dimmed in [1.0, .2]) ...[
      _Scene(dimmed: dimmed, over: _nothing),
      _Scene(dimmed: dimmed, over: const _Glass(FrostedMaterial.slab)),
    ],
    // The dearest and the rarest last.
    for (final face in [FrostedCardVariant.rim, FrostedCardVariant.record])
      for (final oval in [false, true]) ...[
        _Scene(
          oval: oval,
          over: _nothing,
          child: _OnCard(_nothing, face: face),
        ),
        _Scene(
          oval: oval,
          child: _OnCard(_nothing, face: face),
        ),
      ],
    for (final oval in [false, true]) ...[
      _Scene(
        oval: oval,
        over: _nothing,
        child: const Center(child: _Field()),
      ),
      for (final over in const [_nothing, _Glass(FrostedMaterial.bar)])
        _Scene(
          oval: oval,
          over: over,
          child: const _OnCard(_Field(), face: FrostedCardVariant.record),
        ),
    ],
  ];

  static const Widget _nothing = SizedBox(height: 40);

  // Drawn right on the window: too faint by themselves.
  static const List<Widget> _onWindow = [_Page()];

  static List<WidgetBuilder> _built(List<Widget> pieces) => [
    for (final piece in pieces) (_) => piece,
  ];

  @override
  Widget build(BuildContext context) => RawDrawAhead(
    enabled: isOn,
    pieces: _built(_layered),
    windowPieces: _built(_onWindow),
    child: child,
  );
}

// A page of its own: the light, [child], and [over] it a pane, a bar say. [dimmed]
// is how far a sheet has softened it.
//
// Wherever a scroll leaves a disc or a round corner between two pixels, the engine
// may find it a millionth from round and draws an [oval], with programs of its own.
// Here it is one for certain.
class _Scene extends StatelessWidget {
  const _Scene({
    this.child,
    this.over = const _Glass(FrostedMaterial.bar),
    this.dimmed = 0,
    this.oval = false,
  });

  final Widget? child;
  final Widget over;
  final double dimmed;
  final bool oval;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return RawBackdropScope(
      color: t.colorScheme.background,
      child: DefaultTextStyle(
        style: t.textTheme.titleMedium.copyWith(
          color: t.colorScheme.textPrimary,
          decoration: TextDecoration.none,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const FrostedBackdropView(),
            Transform(
              transform: Matrix4.diagonal3Values(1, oval ? 1.0001 : 1, 1),
              child: child ?? const Center(child: Text('08')),
            ),
            if (dimmed > 0)
              RawBackdropBlur(
                sigma: t.materials.soften * dimmed,
                child: ColoredBox(
                  color: t.materials.scrim.withValues(
                    alpha: t.materials.scrim.a * dimmed,
                  ),
                ),
              ),
            over,
          ],
        ),
      ),
    );
  }
}

// One pane with a word on it, its frost [formed] so far.
class _Glass extends StatelessWidget {
  const _Glass(this.material, {this.round = 0, this.formed = 1});

  final FrostedMaterial material;
  final double round, formed;

  @override
  Widget build(BuildContext context) => Center(
    child: FrostedPresence(
      value: formed,
      child: FrostedSurface(
        material: material,
        borderRadius: BorderRadius.circular(round),
        child: const SizedBox(
          width: 320,
          height: 56,
          child: Center(child: Text('08')),
        ),
      ),
    ),
  );
}

// [child] in a card's corner and again free of it, the card whole or [cut] by the
// edge of what scrolls.
class _OnCard extends StatelessWidget {
  const _OnCard(
    this.child, {
    this.cut = false,
    this.face = FrostedCardVariant.plain,
  });

  final Widget child;
  final bool cut;
  final FrostedCardVariant face;

  @override
  Widget build(BuildContext context) {
    final things = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        child,
        Padding(padding: const EdgeInsets.all(20), child: child),
      ],
    );
    final card = SizedBox(
      width: 320,
      child: switch (face) {
        FrostedCardVariant.rim => FrostedCard.rim(
          padding: EdgeInsets.zero,
          child: things,
        ),
        FrostedCardVariant.record => FrostedCard.record(
          hue: context.frostedTheme.hue(0),
          padding: EdgeInsets.zero,
          child: things,
        ),
        _ => FrostedCard(padding: EdgeInsets.zero, child: things),
      },
    );
    return Center(
      child: cut
          ? ClipRect(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: .8,
                child: card,
              ),
            )
          : card,
    );
  }
}

// A sunken field with a dot in a hue's colours.
class _Field extends StatelessWidget {
  const _Field();

  @override
  Widget build(BuildContext context) => FrostedSurface(
    material: FrostedMaterial.well,
    borderRadius: BorderRadius.circular(14),
    padding: const EdgeInsets.all(12),
    child: SizedBox.square(
      dimension: 12,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const CircleBorder(),
          gradient: context.frostedTheme.hue(0).band,
        ),
      ),
    ),
  );
}

enum _Kind { ink, glass, disc, toggle, faint }

// A part as a page has it.
class _Part extends StatelessWidget {
  const _Part(this.kind);

  final _Kind kind;

  @override
  Widget build(BuildContext context) => switch (kind) {
    _Kind.ink => const FrostedButton(onPressed: _none, child: Text('08')),
    _Kind.glass => const FrostedButton.glass(
      onPressed: _none,
      child: Text('08'),
    ),
    _Kind.disc => const FrostedIconButton(
      Text('8'),
      semanticLabel: '',
      onPressed: _none,
    ),
    _Kind.toggle => const FrostedSwitch(
      value: true,
      onChanged: _nothing,
      semanticLabel: '',
    ),
    _Kind.faint => const Opacity(opacity: .5, child: FrostedAvatar('8')),
  };

  static void _none() {}
  static void _nothing(bool _) {}
}

// A page on its way in, half clear and between two pixels.
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 1 / 255,
    child: Transform.translate(
      offset: const Offset(12.4, 0),
      child: const _Scene(child: _OnCard(Text('08'))),
    ),
  );
}
