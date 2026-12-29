import 'package:flutter/widgets.dart';

/// A picture before a row's words, such as an icon, a face or an app's sign: as large as it wants to be, and where the row has less room for
/// it, smaller in the same proportions. A box round it alone would squash it, as it can be high where it may not be wide.
class RowPicture extends StatelessWidget {
  /// Creates it.
  const RowPicture({super.key, required this.child});

  /// The picture.
  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    // One that takes all the room it gets needs an end to it.
    child: LimitedBox(maxWidth: 256, maxHeight: 256, child: child),
  );
}
