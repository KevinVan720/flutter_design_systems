// An iPhone's Reduce Motion is switched, alone or while something on the page changes in the same frame.
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Counts how often it is told and in which phase it is built.
class _Reader extends StatefulWidget {
  const _Reader(this.log, {this.child});

  final List<String> log;
  final Widget? child;

  @override
  State<_Reader> createState() => _ReaderState();
}

class _ReaderState extends State<_Reader> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.log.add('told ${rawReduceMotionOf(context)}');
  }

  @override
  Widget build(BuildContext context) {
    widget.log.add(
      'built ${rawReduceMotionOf(context)} '
      '${SchedulerBinding.instance.schedulerPhase.name}',
    );
    return widget.child ?? const SizedBox(width: 10, height: 10);
  }
}

void main() {
  testWidgets('who reads Reduce Motion is told once and built once, in the '
      "frame's own build, wherever it stands", (tester) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final page = <String>[];
    final inside = <String>[];
    final laidOut = <String>[];
    final underIt = <String>[];
    final row = <String>[];
    final offstage = <String>[];
    final logs = [page, inside, laidOut, underIt, row, offstage];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: _Reader(
          page,
          child: Column(
            children: [
              _Reader(inside),
              LayoutBuilder(
                builder: (context, _) =>
                    _Reader(laidOut, child: _Reader(underIt)),
              ),
              SizedBox(height: 100, child: ListView(children: [_Reader(row)])),
              Offstage(child: _Reader(offstage)),
            ],
          ),
        ),
      ),
    );
    for (final on in [true, false, true]) {
      for (final log in logs) {
        log.clear();
      }
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(reduceMotion: on);
      // Nothing else asks for a frame.
      await tester.pump();
      expect(logs, everyElement(['told $on', 'built $on persistentCallbacks']));
      expect(tester.binding.hasScheduledFrame, isFalse);
    }
  });

  testWidgets('what changes with Reduce Motion is built with the frame', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    SchedulerPhase? phase;
    Widget page(int n) => Directionality(
      textDirection: TextDirection.ltr,
      child: Builder(
        builder: (context) {
          rawReduceMotionOf(context);
          phase = SchedulerBinding.instance.schedulerPhase;
          return Text('$n');
        },
      ),
    );
    await tester.pumpWidget(page(0));
    expect(phase, SchedulerPhase.persistentCallbacks);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    await tester.pumpWidget(page(1));
    expect(phase, SchedulerPhase.persistentCallbacks);
  });

  testWidgets('a kept part goes as Reduce Motion is switched on', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final toaster = GlobalKey<RawToasterState>();
    Widget page({required bool bar}) => Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: RawToaster(
          key: toaster,
          toastBuilder: (context, details) =>
              SizedBox(height: 48, child: Text(details.toast.message)),
          child: Column(
            children: [
              const Expanded(child: SizedBox.expand()),
              if (bar)
                const RawToasterKeepClear(
                  child: SizedBox(height: 80, width: double.infinity),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(page(bar: true));
    toaster.currentState!.show(
      const RawToast(message: 'Saved', duration: null),
    );
    await tester.pumpAndSettle();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    await tester.pumpWidget(page(bar: false));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
