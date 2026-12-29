import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../theme/theme.dart';
import 'button.dart';

/// What leads back from a page: the bars and breadcrumbs that are on it now.
/// Not exported.
class AntWaysBack extends ChangeNotifier {
  final Set<Object> _ways = {};

  /// Whether something leads back.
  bool get isNotEmpty => _ways.isNotEmpty;

  void _add(Object way) {
    if (_ways.add(way)) notifyListeners();
  }

  void _remove(Object way) {
    if (_ways.remove(way)) notifyListeners();
  }
}

/// Where the bars and breadcrumbs under it say that they lead back. Not
/// exported.
class AntWaysBackScope extends InheritedWidget {
  /// [child], whose ways back go into [ways].
  const AntWaysBackScope({super.key, required this.ways, required super.child});

  /// The ways back from what is under it.
  final AntWaysBack ways;

  @override
  bool updateShouldNotify(AntWaysBackScope old) => old.ways != ways;
}

/// Says that [child] leads back while [leads]. Not exported.
class AntLeadsBack extends StatefulWidget {
  /// [child], a way back while [leads].
  const AntLeadsBack({super.key, this.leads = true, required this.child});

  /// Whether it leads back.
  final bool leads;

  /// The bar or the breadcrumb.
  final Widget child;

  @override
  State<AntLeadsBack> createState() => _AntLeadsBackState();
}

class _AntLeadsBackState extends State<AntLeadsBack> {
  AntWaysBack? _ways;

  void _tell() => widget.leads ? _ways?._add(this) : _ways?._remove(this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ways = context
        .dependOnInheritedWidgetOfExactType<AntWaysBackScope>()
        ?.ways;
    if (ways != _ways) _ways?._remove(this);
    _ways = ways;
    _tell();
  }

  @override
  void didUpdateWidget(AntLeadsBack old) {
    super.didUpdateWidget(old);
    _tell();
  }

  @override
  void deactivate() {
    _ways?._remove(this);
    _ways = null;
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Round the pages of the places of an app: a page opened over the first one of
/// its place has a way back at its head. Not exported.
class AntPlacesScope extends InheritedWidget {
  /// The pages [child].
  const AntPlacesScope({
    super.key,
    required this.showBack,
    required this.ways,
    required super.child,
  });

  /// Whether a page has a way back where nothing else leads back.
  final bool showBack;

  /// What leads back outside the pages, such as a breadcrumb in the header.
  final AntWaysBack ways;

  @override
  bool updateShouldNotify(AntPlacesScope old) =>
      old.showBack != showBack || old.ways != ways;
}

/// The page [child] with a way back at its head, on a computer in an
/// [AntPlacesScope], where nothing on the page leads back. Not exported.
class AntWayBack extends StatefulWidget {
  /// The page [child].
  const AntWayBack({super.key, required this.child});

  /// The page.
  final Widget child;

  @override
  State<AntWayBack> createState() => _AntWayBackState();
}

class _AntWayBackState extends State<AntWayBack> {
  final AntWaysBack _own = AntWaysBack();
  AntPlacesScope? _places;
  // Whether there is a page to go back to, whether the head shows, and whether
  // a frame is on its way that looks again.
  bool _canGo = false, _shown = false, _waits = false;

  @override
  void initState() {
    super.initState();
    _own.addListener(_changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final places = context.dependOnInheritedWidgetOfExactType<AntPlacesScope>();
    if (places?.ways != _places?.ways) {
      _places?.ways.removeListener(_changed);
      places?.ways.addListener(_changed);
    }
    _places = places;
  }

  @override
  void dispose() {
    _places?.ways.removeListener(_changed);
    _own.dispose();
    super.dispose();
  }

  bool get _wanted =>
      _canGo && !_own.isNotEmpty && !(_places?.ways.isNotEmpty ?? true);

  // A bar says so as it is built: the head hears it as it is laid out, right
  // after. One built later than that is heard after the frame.
  void _changed() {
    if (_waits) return;
    _waits = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _waits = false;
      if (mounted && _shown != _wanted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    // The same page in the same place, whatever stands over it.
    final page = AntWaysBackScope(ways: _own, child: widget.child);
    final places = _places;
    if (places == null) return page;
    _canGo =
        places.showBack &&
        !AntTheme.of(context).isMobile &&
        (ModalRoute.canPopOf(context) ?? false);
    final head = _wanted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, _) =>
              (_shown = _wanted) ? const _Head() : const SizedBox.shrink(),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: head,
            child: page,
          ),
        ),
      ],
    );
  }
}

class _Head extends StatelessWidget {
  const _Head();

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      // The arrow stands on the line of a page 24 from its side.
      padding: const EdgeInsetsDirectional.fromSTEB(9, 12, 24, 0),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AntButton(
          type: AntButtonType.text,
          icon: const AntIcon(AntIcons.arrowLeftOutlined),
          onPressed: () => Navigator.maybePop(context),
          child: Text(RawWidgetsLocalizations.of(context).backButtonTooltip),
        ),
      ),
    ),
  );
}
