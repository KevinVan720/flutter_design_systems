import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown;

/// Tells [builder] whether [node] has the focus from the keyboard. After a
/// press with a mouse or a finger it doesn't show.
class CivicKeyFocus extends StatefulWidget {
  /// Follows [node].
  const CivicKeyFocus({super.key, required this.node, required this.builder});

  /// The focus node.
  final FocusNode node;

  /// Builds the content.
  final Widget Function(BuildContext context, bool shown) builder;

  @override
  State<CivicKeyFocus> createState() => _CivicKeyFocusState();
}

class _CivicKeyFocusState extends State<CivicKeyFocus> {
  bool _isShown = false;
  late final RawFocusShown _shown = RawFocusShown((on) {
    if (mounted && on != _isShown) setState(() => _isShown = on);
  });

  @override
  void initState() {
    super.initState();
    widget.node.addListener(_changed);
    _changed();
  }

  @override
  void didUpdateWidget(CivicKeyFocus old) {
    super.didUpdateWidget(old);
    if (old.node != widget.node) {
      old.node.removeListener(_changed);
      widget.node.addListener(_changed);
      _changed();
    }
  }

  @override
  void dispose() {
    widget.node.removeListener(_changed);
    _shown.dispose();
    super.dispose();
  }

  void _changed() => _shown.onFocusChange(widget.node.hasFocus);

  @override
  Widget build(BuildContext context) => widget.builder(context, _isShown);
}
