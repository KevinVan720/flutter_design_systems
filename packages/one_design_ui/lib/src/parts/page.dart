import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/theme.dart';

/// A page whose foot fades out, and what floats there: a search field, the
/// words that save a form.
///
/// A list on it ends clear of [foot]: its room is in the page's
/// [MediaQueryData.padding].
///
/// ```dart
/// OnePage(
///   foot: OneSearchField(
///     floats: true,
///     hintText: 'Search settings',
///     onChanged: find,
///   ),
///   child: CustomScrollView(slivers: slivers),
/// )
/// ```
///
/// {@category App}
class OnePage extends StatefulWidget {
  /// [child] with [foot] over its foot.
  const OnePage({super.key, this.foot, required this.child});

  /// What floats in the middle of the page's foot.
  final Widget? foot;

  /// The page: a scroll view.
  final Widget child;

  @override
  State<OnePage> createState() => _OnePageState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('foot', value: foot != null, ifTrue: 'with a foot'),
    );
  }
}

class _OnePageState extends State<OnePage> {
  double _height = 52;

  void _measured(double height) {
    if ((height - _height).abs() < 0.5) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _height = height);
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final foot = widget.foot;
    final color = OneTheme.of(context).colors.page;
    final under = math.max(22.0, media.padding.bottom);
    // Over a bar with an app's places the page fades already.
    final fades = foot != null || media.padding.bottom < 60;
    final fade = foot == null ? 104.0 : under + _height + 30;
    return Stack(
      fit: StackFit.expand,
      children: [
        MediaQuery(
          data: foot == null
              ? media
              : media.copyWith(
                  padding: media.padding.copyWith(bottom: under + _height + 16),
                ),
          child: widget.child,
        ),
        if (fades)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: fade,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: 0),
                      color.withValues(alpha: 0.92),
                    ],
                    stops: const [0, 0.92],
                  ),
                ),
              ),
            ),
          ),
        if (foot != null)
          RawAboveKeyboard(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, under),
                child: _Measured(
                  onChanged: _measured,
                  child: RawToasterKeepClear(child: foot),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Tells how high [child] was laid out.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onChanged, required super.child});

  final ValueChanged<double> onChanged;

  @override
  _RenderMeasured createRenderObject(BuildContext context) =>
      _RenderMeasured(onChanged);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) =>
      renderObject.onChanged = onChanged;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onChanged);

  ValueChanged<double> onChanged;

  @override
  void performLayout() {
    super.performLayout();
    onChanged(size.height);
  }
}
