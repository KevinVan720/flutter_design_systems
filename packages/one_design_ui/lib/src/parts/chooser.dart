import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'field.dart';
import 'popover.dart';
import 'select.dart' show oneOpeningMotion;
import 'sheet.dart';

/// Builds the field of a [OneChooser].
typedef OneChooserFieldBuilder = Widget Function(
  BuildContext context, {
  required bool isOpen,
  required VoidCallback open,
});

// The widest a panel stands: on a phone it ends where its field does, if a
// month has room there.
double _widest(RawPopoverInfo info) {
  final field = info.anchorRect.width;
  return info.maxSize.width < 464 && field >= 304 && field < info.maxSize.width
      ? field
      : info.maxSize.width;
}

/// Opens what a field has to choose from: a popover, or a sheet on a phone.
class OneChooser extends StatefulWidget {
  /// The field of [fieldBuilder], which opens what [builder] builds.
  const OneChooser({
    super.key,
    required this.title,
    this.semanticLabel,
    required this.fieldBuilder,
    required this.builder,
  });

  /// The title of the sheet.
  final String title;

  /// The name of the popover for a screen reader; null reads the [title].
  final String? semanticLabel;

  /// Builds the field.
  final OneChooserFieldBuilder fieldBuilder;

  /// Builds what is to be chosen from. Call `close` to close it.
  final Widget Function(BuildContext context, VoidCallback close) builder;

  @override
  State<OneChooser> createState() => _OneChooserState();
}

class _OneChooserState extends State<OneChooser> {
  bool _sheet = false;

  // A calendar keeps its own width and height; where it has no room under its
  // field it opens over it.
  static const _placement = RawPopoverPlacement(
    gap: 8,
    align: RawPopoverAlign.start,
    fit: RawPopoverFit.whole,
    matchAnchorWidth: false,
  );

  static bool _onPhone(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    return RawTapTargets.of(context).inputOn() == RawInput.touch &&
        window.width < 600 &&
        window.height > window.width;
  }

  Future<void> _showSheet() async {
    setState(() => _sheet = true);
    await showOneBottomSheet<void>(
      context: context,
      title: Text(widget.title),
      semanticLabel: widget.semanticLabel ?? widget.title,
      // A calendar goes from side to side.
      style: const OneStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.fromLTRB(10, 0, 10, 15)),
      ),
      builder: (context) => Center(
        heightFactor: 1,
        child: widget.builder(context, Navigator.of(context).pop),
      ),
    );
    if (mounted) setState(() => _sheet = false);
  }

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: oneOpeningMotion,
    consumeOutsideTaps: true,
    semanticLabel: widget.semanticLabel ?? widget.title,
    placement: _placement,
    anchorBuilder: (context, anchor) => widget.fieldBuilder(
      context,
      isOpen: _sheet || anchor.isOpen,
      open: _onPhone(context) ? _showSheet : anchor.toggle,
    ),
    overlayBuilder: (context, info) => OneClearOfWords(
      side: info.side,
      child: ConstrainedBox(
        constraints: BoxConstraints.loose(
          Size(_widest(info), info.maxSize.height),
        ),
        child: OneFloating(
          info: info,
          style: const OneStyle(
            padding: WidgetStatePropertyAll(EdgeInsets.all(14)),
          ),
          child: SingleChildScrollView(
            child: widget.builder(context, info.close),
          ),
        ),
      ),
    ),
  );
}
