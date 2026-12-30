import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Says whether the focus ring is shown around a field that is typed in: only
/// when the focus came with a key, such as Tab.
class WeFocusLine extends StatefulWidget {
  /// Calls [builder] for a field that has the focus when [focused].
  const WeFocusLine({super.key, required this.focused, required this.builder});

  /// Whether it has the focus.
  final bool focused;

  /// Builds the field, with or without the ring.
  final Widget Function(BuildContext context, bool line) builder;

  @override
  State<WeFocusLine> createState() => _WeFocusLineState();
}

class _WeFocusLineState extends State<WeFocusLine> {
  late final RawFocusShown _shown;
  bool _arrives = false;
  bool _line = false;

  @override
  void initState() {
    super.initState();
    _shown = RawFocusShown(_heard);
    if (widget.focused) _tell();
  }

  @override
  void didUpdateWidget(WeFocusLine old) {
    super.didUpdateWidget(old);
    if (widget.focused != old.focused) _tell();
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  void _tell() {
    _arrives = true;
    _shown.onFocusChange(widget.focused);
    _arrives = false;
  }

  // The first word counts; a press later takes the line away, a key does not
  // bring it.
  void _heard(bool shown) {
    if (_arrives) {
      _line = shown;
    } else if (_line && !shown) {
      setState(() => _line = false);
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _line);
}
