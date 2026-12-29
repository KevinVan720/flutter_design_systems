import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'menu.dart';
import 'menu_item.dart';
import 'over_all.dart' show navigatorOver;
import 'stay_route.dart';

/// Opens a menu of [items] out of the widget at [context], and ends once the menu closes: after the item that was chosen has been called, or
/// after a tap beside it, Escape or the system's back.
///
/// It is for a menu that something other than its button opens, as a row's own key, a shortcut or a link in a text. A button that has a menu
/// is a [GlassMenu], and a long press on a card or a picture a `GlassContextMenu`.
///
/// The menu is the same as a [GlassMenu]'s: on an iPhone and an iPad glass that grows out of the widget and goes back into it, with a Mac's
/// sizes a Mac's menu under it. [semanticLabel] is what a screen reader calls it. With [fixedOrder] the rows stand in the order of [items]
/// from the top down also where the menu opens upwards.
///
/// ```dart
/// GlassListRow(
///   title: const Text('Kyoto'),
///   trailing: Builder(
///     builder: (context) => GlassButton.plain(
///       semanticLabel: 'More',
///       icon: const Icon(Symbols.more_horiz),
///       onPressed: () => showGlassMenu(
///         context,
///         semanticLabel: 'Kyoto',
///         items: [
///           GlassMenuItem(label: 'Rename', onPressed: rename),
///           GlassMenuItem(label: 'Delete', isDestructiveAction: true, onPressed: delete),
///         ],
///       ),
///     ),
///   ),
/// )
/// ```
Future<void> showGlassMenu(
  BuildContext context, {
  required List<GlassMenuItem> items,
  bool fixedOrder = false,
  String? semanticLabel,
  Brightness? brightness,
}) {
  final (navigator, look) = navigatorOver(context);
  // A key that is down now, or a screen reader, is what opened it: the keyboard then starts on the first row.
  final keys =
      HardwareKeyboard.instance.logicalKeysPressed.isNotEmpty ||
      MediaQuery.accessibleNavigationOf(context);
  return navigator.push(
    StayRoute<void>(
      look: look,
      bars: false,
      builder: (open, onOpenChanged) => _At(
        anchor: context,
        stage: navigator.overlay!.context,
        child: GlassMenu.internal(
          items: items,
          fixedOrder: fixedOrder,
          semanticLabel: semanticLabel,
          brightness: brightness,
          glass: false,
          button: false,
          shown: open,
          onShownChanged: onOpenChanged,
          keys: keys,
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
}

// Lays [child] where [anchor] lies on [stage], also once the screen has turned.
class _At extends StatefulWidget {
  const _At({required this.anchor, required this.stage, required this.child});

  final BuildContext anchor, stage;
  final Widget child;

  @override
  State<_At> createState() => _AtState();
}

class _AtState extends State<_At> {
  late Rect _place = _found()!;
  Size? _screen;

  // Null where the widget has gone.
  Rect? _found() {
    if (!widget.anchor.mounted || !widget.stage.mounted) return null;
    final box = widget.anchor.findRenderObject(),
        stage = widget.stage.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return MatrixUtils.transformRect(
      box.getTransformTo(stage),
      Offset.zero & box.size,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = MediaQuery.sizeOf(context);
    if (_screen != null && screen != _screen) {
      // The page is laid out for the new screen in this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final place = mounted ? _found() : null;
        if (place != null) setState(() => _place = place);
      });
    }
    _screen = screen;
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [Positioned.fromRect(rect: _place, child: widget.child)],
  );
}
