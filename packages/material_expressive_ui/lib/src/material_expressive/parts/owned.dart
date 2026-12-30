/// Makes a controller for a part of the page.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Makes a [ChangeNotifier] with [create] once, gives it to [builder], and
/// disposes it at the end.
class ExpressiveOwned<T extends ChangeNotifier> extends StatefulWidget {
  /// Makes one with [create] for [builder].
  const ExpressiveOwned({
    required this.create,
    required this.builder,
    super.key,
  });

  /// Makes it, once.
  final T Function() create;

  /// Builds the child with it.
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<ExpressiveOwned<T>> createState() => _ExpressiveOwnedState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<T Function()>.has('create', create))
      ..add(
        ObjectFlagProperty<Widget Function(BuildContext context, T value)>.has(
          'builder',
          builder,
        ),
      );
  }
}

class _ExpressiveOwnedState<T extends ChangeNotifier>
    extends State<ExpressiveOwned<T>> {
  late final T _value = widget.create();

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}
