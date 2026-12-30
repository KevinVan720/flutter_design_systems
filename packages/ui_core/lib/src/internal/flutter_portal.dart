import 'package:flutter/widgets.dart';

/// Round an [OverlayPortal], or what Flutter builds on one ([RawMenuAnchor],
/// [RawAutocomplete], [RawTooltip]).
///
/// The box a portal leaves round its child paints nothing, but its type is
/// private. This finds it out, for the glass that asks what may lie under it.
class FlutterPortal extends StatelessWidget {
  /// Round [child].
  const FlutterPortal({super.key, required this.child});

  /// The portal, or what builds it.
  final Widget child;

  /// The type of the box a portal leaves; null before one was built.
  static Type? type;

  @override
  Widget build(BuildContext context) => child;

  @override
  StatelessElement createElement() => _Element(this);
}

class _Element extends StatelessElement {
  _Element(super.widget);

  @override
  void mount(Element? parent, Object? newSlot) {
    super.mount(parent, newSlot);
    if (FlutterPortal.type == null) _find(this);
  }

  void _find(Element above) => above.visitChildren((e) {
    if (e.widget is OverlayPortal) {
      FlutterPortal.type = e.renderObject.runtimeType;
    } else if (e is ComponentElement) {
      _find(e);
    }
  });
}
