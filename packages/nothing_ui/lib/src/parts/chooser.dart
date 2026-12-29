import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'calendar.dart';
import 'dialog.dart';
import 'field.dart';
import 'opening.dart';
import 'popover.dart';
import 'sheet.dart';

/// Builds the field of a [NothingChooser].
typedef NothingChooserFieldBuilder = Widget Function(
  BuildContext context, {
  required bool isOpen,
  required VoidCallback open,
});

/// What a field gives to choose from: beside the field in a popover, and in a
/// sheet or a dialog under a finger on a phone. Not exported.
class NothingChooser extends StatefulWidget {
  /// The field of [fieldBuilder], which opens what [builder] builds.
  const NothingChooser({
    super.key,
    required this.title,
    this.semanticLabel,
    required this.fieldBuilder,
    required this.builder,
    this.dialogBuilder,
    this.calendar = false,
  });

  /// The sheet's heading.
  final String title;

  /// The popover's name for a screen reader; [title] when null.
  final String? semanticLabel;

  /// The field.
  final NothingChooserFieldBuilder fieldBuilder;

  /// What there is to choose from. It closes what it stands on with its second
  /// argument.
  final Widget Function(BuildContext context, VoidCallback close) builder;

  /// What stands in place of the sheet on a phone: a dialog with its own ground.
  /// The popover then has no room round what [builder] builds.
  final Widget Function(BuildContext context, VoidCallback close)?
  dialogBuilder;

  /// Whether it is a calendar. In a phone's window it is as wide as its field.
  final bool calendar;

  @override
  State<NothingChooser> createState() => _NothingChooserState();
}

class _NothingChooserState extends State<NothingChooser> {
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
    final name = widget.semanticLabel ?? widget.title;
    if (widget.dialogBuilder case final build?) {
      await showNothingDialog<void>(
        context: context,
        semanticLabel: name,
        builder: (context) => build(context, Navigator.of(context).pop),
      );
    } else {
      await showNothingBottomSheet<void>(
        context: context,
        title: Text(widget.title),
        semanticLabel: name,
        builder: (context) => Center(
          heightFactor: 1,
          child: widget.builder(context, Navigator.of(context).pop),
        ),
      );
    }
    if (mounted) setState(() => _sheet = false);
  }

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: nothingOpeningMotion,
    semanticLabel: widget.semanticLabel ?? widget.title,
    placement: _placement,
    anchorBuilder: (context, anchor) => widget.fieldBuilder(
      context,
      isOpen: _sheet || anchor.isOpen,
      open: _onPhone(context) ? _showSheet : anchor.toggle,
    ),
    overlayBuilder: (context, info) {
      final field = info.anchorRect.width;
      final spread =
          widget.calendar &&
          MediaQuery.sizeOf(context).width < 600 &&
          field <= info.maxSize.width &&
          field >= _least(context);
      final child = widget.builder(context, info.close);
      return NothingClearOfWords(
        side: info.side,
        child: ConstrainedBox(
          constraints: BoxConstraints.loose(info.maxSize)
              .tighten(width: spread ? field : null),
          child: NothingFloating(
            animation: info.animation,
            alignment: nothingOpensFrom(info),
            clip: widget.dialogBuilder != null,
            style: NothingStyle(
              padding: WidgetStatePropertyAll(
                widget.dialogBuilder == null
                    ? const EdgeInsets.all(12)
                    : EdgeInsets.zero,
              ),
            ),
            child: SingleChildScrollView(
              child: spread ? NothingSpread(child: child) : child,
            ),
          ),
        ),
      );
    },
  );

  // Seven days and the room at their sides: under a field that is narrower the
  // calendar keeps its own width.
  double _least(BuildContext context) =>
      7 * NothingMonths.dayOf(context, dense: widget.dialogBuilder != null) +
      24;
}
