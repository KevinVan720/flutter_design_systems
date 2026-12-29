import 'package:flutter/widgets.dart';

import 'over_all.dart' show navigatorOver;
import 'sheet.dart';

/// Brings a [GlassSheet] up over the page, with what [builder] makes on it, and hands back what it was closed with.
///
/// What lies on it closes it with `Navigator.pop(context, answer)`. A tap beside it, a pull, Escape and the system's back close it with null,
/// unless it isn't [dismissible]: then only a pop does. For a sheet that belongs to the page's own state, or beside which the page can still
/// be used ([GlassSheet.undimmedUpTo]), put a [GlassSheet] round the page.
///
/// It is laid in the [Navigator] of [context], or in the outermost one where that is in a [Navigator] under a tab bar or the like.
///
/// ```dart
/// final colour = await showGlassSheet<Color>(
///   context,
///   semanticLabel: 'Colour',
///   builder: (context) => Colours(onChosen: (colour) => Navigator.pop(context, colour)),
/// );
/// ```
Future<T?> showGlassSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Key? from,
  List<double>? heights,
  Size cardSize = const Size(580, 660),
  double margin = 8,
  Color? barrierColor,
  bool dismissible = true,
  bool? grabber,
  bool grouped = false,
  String? semanticLabel,
  Brightness? brightness,
}) {
  final (navigator, look) = navigatorOver(context);
  return navigator.push(
    _SheetRoute<T>(
      look: look,
      sheet: (open, onOpenChanged) => GlassSheet(
        open: open,
        onOpenChanged: onOpenChanged,
        from: from,
        heights: heights,
        cardSize: cardSize,
        margin: margin,
        barrierColor: barrierColor,
        dismissible: dismissible,
        grabber: grabber,
        grouped: grouped,
        semanticLabel: semanticLabel,
        brightness: brightness,
        content: builder,
        child: const SizedBox.expand(),
      ),
      dismissible: dismissible,
    ),
  );
}

// The sheet's stay in the navigator. It brings its own motion, its own darkness over the page and its own ways out.
class _SheetRoute<T> extends PopupRoute<T> {
  _SheetRoute({
    required this.look,
    required this.sheet,
    required this.dismissible,
  });

  final Widget Function(Widget sheet) look;
  final Widget Function(bool open, ValueChanged<bool> onOpenChanged) sheet;
  final bool dismissible;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  // As long as the sheet takes to go: it is at the foot of the screen by then, whatever it was closed by.
  @override
  Duration get transitionDuration => const Duration(milliseconds: 500);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => look(
    PopScope(
      canPop: dismissible,
      child: _Stay(animation: animation, sheet: sheet),
    ),
  );
}

class _Stay extends StatefulWidget {
  const _Stay({required this.animation, required this.sheet});

  final Animation<double> animation;
  final Widget Function(bool open, ValueChanged<bool> onOpenChanged) sheet;

  @override
  State<_Stay> createState() => _StayState();
}

class _StayState extends State<_Stay> {
  // It opens a frame after it was laid down, and so comes up.
  bool _begun = false;

  bool get _stays => widget.animation.status.isForwardOrCompleted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _begun = true);
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.animation,
    builder: (context, _) => widget.sheet(_begun && _stays, (open) {
      // Not once more while it goes already, which would close the page under it.
      if (!open && _stays) Navigator.pop(context);
    }),
  );
}
