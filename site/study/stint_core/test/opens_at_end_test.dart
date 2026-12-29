// A page that opens at its end stands a hair past it, by rounding, and springs back
// from there while it is laid out. What looks another way once the page has gone
// under it can't be built then.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

void main() {
  bool? under;
  for (final (name, round) in <(String, Widget Function(Widget page))>[
    (
      'a fade under a bar',
      (page) => FadesUnder(ground: const Color(0xFFFFFFFF), child: page),
    ),
    (
      'a bar',
      (page) => UnderBar(
        builder: (context, isUnder) {
          under = isUnder;
          return page;
        },
      ),
    ),
  ]) {
    testWidgets('$name over a page that opens at its end', (tester) async {
      final model = StintController(StintRepository(clock: () => studyMorning));
      for (var tenth = 1; tenth < 20; tenth++) {
        final scroll = ScrollController(initialScrollOffset: 1e6);
        final host = GlobalKey<_HostState>();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(),
              child: StudioScope(
                crew: model.crew,
                host: host,
                child: _Host(
                  key: host,
                  model: model,
                  builder: () => round(
                    SingleChildScrollView(
                      controller: scroll,
                      child: SizedBox(height: 900 + tenth / 10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(
          tester.takeException(),
          isNull,
          reason: '${900 + tenth / 10} high',
        );
        await tester.pumpAndSettle();
        expect(under ?? true, isTrue);
        await tester.pumpWidget(const SizedBox());
        scroll.dispose();
      }
      model.dispose();
    });
  }
}

class _Host extends StatefulWidget {
  const _Host({super.key, required this.model, required this.builder});

  final StintController model;
  final Widget Function() builder;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with StudioHost<_Host> {
  @override
  StintController get c => widget.model;

  @override
  StudioKit get kit => throw UnimplementedError();

  @override
  bool get beside => false;

  @override
  Widget? get searchAct => null;

  // Built under the host, which its pages ask.
  @override
  Widget build(BuildContext context) =>
      Builder(builder: (_) => widget.builder());
}
