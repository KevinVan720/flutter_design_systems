// The small parts' tests on parts drawn as plainly as they can be: a design
// system that adds nothing passes every one of them.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/small_parts.dart';

// Fades and grows from nothing, in its own place.
Widget _fade(Animation<double> presence, Widget child) => FadeTransition(
  opacity: presence.drive(
    Animatable.fromCallback((t) => t.clamp(0, 1).toDouble()),
  ),
  child: child,
);

class _Words extends RawArrivalPainter {
  const _Words();

  @override
  void paintArrival(Canvas canvas, RawArrival arrival) => arrival.paint();
}

// One shape for each state, all in the ink of the text.
class _Shapes extends CustomPainter {
  _Shapes(this.details, this.ink) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final middle = box.center, r = size.shortestSide * .4;
    for (final state in RawWorkState.values) {
      final share = details.shareOf(state).clamp(0.0, 1.0);
      if (share == 0) continue;
      final fill = Paint()..color = ink.withValues(alpha: share);
      final line = Paint()
        ..color = fill.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * .4;
      switch (state) {
        case RawWorkState.waiting:
          canvas.drawCircle(middle, r, line);
        case RawWorkState.working:
          canvas.drawArc(
            Rect.fromCircle(center: middle, radius: r),
            details.turn * 2 * math.pi,
            math.pi,
            false,
            line,
          );
        case RawWorkState.needsYou:
          canvas.drawRect(
            Rect.fromCenter(center: middle, width: r * .5, height: r * 2),
            fill,
          );
        case RawWorkState.paused:
          for (final side in [-.7, .7]) {
            canvas.drawRect(
              Rect.fromCenter(
                center: middle.translate(r * side, 0),
                width: r * .5,
                height: r * 2,
              ),
              fill,
            );
          }
        case RawWorkState.done:
          canvas.drawCircle(middle, r, fill);
        case RawWorkState.failed:
          canvas
            ..drawLine(middle.translate(-r, -r), middle.translate(r, r), line)
            ..drawLine(middle.translate(-r, r), middle.translate(r, -r), line);
      }
    }
  }

  @override
  bool shouldRepaint(_Shapes old) => old.details != details || old.ink != ink;
}

class _Bars extends CustomPainter {
  _Bars(this.details, this.ink, this.direction);

  final RawSoundBarsDetails details;
  final Color ink;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (details.states.contains(WidgetState.focused)) {
      canvas.drawRect(
        (Offset.zero & size).inflate(4),
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    final step = size.width / math.max(1, details.bars.length);
    for (final (i, level) in details.bars.indexed) {
      final along = (i + .5) * step;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(
            direction == TextDirection.ltr ? along : size.width - along,
            size.height / 2,
          ),
          width: 3,
          height: math.max(3, level * size.height),
        ),
        Paint()
          ..color = i < details.played * details.bars.length
              ? ink
              : ink.withValues(alpha: .4),
      );
    }
  }

  @override
  bool shouldRepaint(_Bars old) => old.details != details;
}

Color _ink(BuildContext context) => DefaultTextStyle.of(context).style.color!;

Widget _bars(BuildContext context, RawSoundBarsDetails details) => CustomPaint(
  size: Size.infinite,
  painter: _Bars(details, _ink(context), Directionality.of(context)),
);

class _Field extends StatefulWidget {
  const _Field();

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditableText(
    controller: _controller,
    focusNode: _focusNode,
    style: DefaultTextStyle.of(context).style.copyWith(fontSize: 14),
    cursorColor: _ink(context),
    backgroundCursorColor: _ink(context),
  );
}

void main() => testSmallParts(
  SmallParts(
    app: (child, {required brightness, required locale}) {
      final dark = brightness == Brightness.dark;
      return WidgetsApp(
        color: const Color(0xFF000000),
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          RawWidgetsLocalizations.widgetsDelegate,
        ],
        builder: (context, _) => ColoredBox(
          color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
          child: DefaultTextStyle(
            style: TextStyle(
              color: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
            ),
            // The page has the focus, as a route's has.
            child: Overlay.wrap(
              child: FocusTraversalGroup(
                policy: ReadingOrderTraversalPolicy(
                  requestFocusCallback: rawFocusInView,
                ),
                child: FocusScope(autofocus: true, child: child),
              ),
            ),
          ),
        ),
      );
    },
    swap: (value, builder) => RawSwap(
      value: value,
      builder: builder,
      transitionBuilder: (context, details, child) =>
          _fade(details.presence, child),
    ),
    animatedRows: (items, builder) => RawAnimatedRows(
      items: items,
      // Timed: such a row reports that it has gone while the list is still
      // being gone through.
      motion: const RawMotion.timed(duration: Duration(milliseconds: 200)),
      itemBuilder: builder,
      transitionBuilder: (context, details, child) =>
          _fade(details.presence, child),
    ),
    counter: (value) => RawCounter(
      value: value,
      transitionBuilder: (context, details, isUp, child) =>
          _fade(details.presence, child),
    ),
    arrivingText: (text, done) => RawArrivingText(
      TextSpan(text: text),
      done: done,
      painter: const _Words(),
    ),
    followEnd: _followed,
    followEndAt: (controller, alignment, child) =>
        _followed(controller, 0, child, alignment: alignment),
    followEndInset: (controller, alignment, inset, child) =>
        _followed(controller, 0, child, alignment: alignment, inset: inset),
    surfaces: {
      'plain box': (child) =>
          Padding(padding: const EdgeInsets.all(8), child: child),
    },
    textField: () => const _Field(),
    workMark: (state, size) => RawWorkMark(
      state: state,
      builder: (context, details) => CustomPaint(
        size: Size.square(MediaQuery.textScalerOf(context).scale(size)),
        painter: _Shapes(details, _ink(context)),
      ),
    ),
    codeBlock: (lines, label) => Builder(
      builder: (context) => RawCodeBlock(
        lines: lines,
        lineNumbers: true,
        // Room for the scroll bar.
        padding: const EdgeInsets.only(bottom: 12),
        textStyle: DefaultTextStyle.of(context).style,
        builder: (context, details, child) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            RawButton(
              onPressed: details.copy,
              builder: (context, states, _) =>
                  Text(RawWidgetsLocalizations.of(context).copyButtonLabel),
            ),
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: details.isFocused ? Border.all(width: 2) : null,
              ),
              child: child,
            ),
          ],
        ),
      ),
    ),
    soundBars: (levels, position, duration, onSeek) => RawSoundBars(
      levels: levels,
      position: position,
      duration: duration,
      onSeek: onSeek,
      builder: _bars,
    ),
    recording: (level) => RawSoundBars.recording(level: level, builder: _bars),
  ),
);

Widget _followed(
  ScrollController controller,
  int newCount,
  Widget child, {
  AlignmentGeometry alignment = Alignment.bottomCenter,
  EdgeInsetsGeometry inset = const EdgeInsets.all(8),
}) => RawFollowEnd(
  controller: controller,
  alignment: alignment,
  builder: (context, details, child) {
    final words = RawWidgetsLocalizations.of(context);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (!details.isFollowing)
          Positioned.fill(
            child: Padding(
              padding: inset,
              child: Align(
                alignment: details.alignment,
                child: RawButton(
                  onPressed: details.toEnd,
                  builder: (context, states, _) => Text(
                    newCount == 0
                        ? words.followEndLabel
                        : words.newCountLabel(newCount),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  },
  child: child,
);
