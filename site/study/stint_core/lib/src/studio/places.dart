import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import 'studio.dart';

/// What a page shows once the studio's work is there: until then that it is
/// being fetched, and when that failed, the way to try again.
class WhenReady extends StatelessWidget {
  const WhenReady(this.host, {super.key, required this.builder});

  final StudioHost host;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => switch (host.c.state) {
    DataState.ready => builder(context),
    DataState.error => host.kit.failed(
      context,
      title: host.w.loadError,
      help: host.w.retryHelp,
      onRetry: host.c.refresh,
    ),
    DataState.loading => host.kit.loading(context, host.w.loading),
  };
}

/// A place whose list opens pages. Beside the look's own list of rooms and
/// chats, which has the same names, the opened page stands in the place itself;
/// elsewhere it comes in over the list, and a finger from the edge takes it out
/// again.
class PlaceThatOpens extends StatelessWidget {
  const PlaceThatOpens({
    super.key,
    required this.host,
    required this.navigator,
    required this.opened,
    required this.close,
    required this.list,
    required this.page,
  });

  final StudioHost host;
  final GlobalKey<NavigatorState> navigator;
  final String? Function() opened;
  final VoidCallback close;
  final Widget Function() list;
  final Widget Function(String id, VoidCallback? back) page;

  @override
  Widget build(BuildContext context) {
    if (host.beside) {
      return switch (opened()) {
        final id? => KeyedSubtree(key: ValueKey(id), child: page(id, null)),
        null => list(),
      };
    }
    return NavigatorPopHandler<void>(
      onPopWithResult: (_) => navigator.currentState?.maybePop(),
      child: Semantics(
        explicitChildNodes: true,
        child: Navigator(
          key: navigator,
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            pageBuilder: (_, _, _) => ListenableBuilder(
              listenable: host.crew,
              builder: (_, _) => RawListDetail<bool>(
                sideBySide: false,
                selectedItem: opened() == null ? null : true,
                onSelectedItemChanged: (open) {
                  if (open == null) close();
                },
                listBuilder: (_) => list(),
                detailRouteBuilder: host.kit.route,
                detailBuilder: (_, _) => _OpenedPage(
                  crew: host.crew,
                  opened: opened,
                  builder: (id) => page(id, close),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The page opened over its place's list. While it leaves it still shows what
/// it showed.
class _OpenedPage extends StatefulWidget {
  const _OpenedPage({
    required this.crew,
    required this.opened,
    required this.builder,
  });

  final StintCrew crew;
  final String? Function() opened;
  final Widget Function(String id) builder;

  @override
  State<_OpenedPage> createState() => _OpenedPageState();
}

class _OpenedPageState extends State<_OpenedPage> {
  String? id;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.crew,
    builder: (_, _) {
      id = widget.opened() ?? id;
      return switch (id) {
        final id? => KeyedSubtree(key: ValueKey(id), child: widget.builder(id)),
        null => const SizedBox.shrink(),
      };
    },
  );
}
