part of '../stint_one_design.dart';

/// On a phone: the place with the bar of places at its foot, and over it, each
/// as a page of its own, what has been opened from it.
extension _Pages on _WorkspaceState {
  Widget pages(Widget Function(Widget place) shell) {
    final setting = this.setting.value;
    final task = c.draft?.task.id;
    final project = c.openedProject;
    return NavigatorPopHandler<void>(
      onPopWithResult: (_) => phoneNavigator.currentState?.maybePop(),
      child: _Drawn(
        child: Navigator(
          key: phoneNavigator,
          onDidRemovePage: _closed,
          pages: [
            _Opened(
              const ValueKey('place'),
              isOpen: () => true,
              builder: () => shell(_placeOnPhone(_base)),
            ),
            if (_seeks)
              _Opened(
                const ValueKey(_search),
                fades: true,
                isOpen: () => _seeks,
                builder: () => _taskList(room: false, seeking: true),
              ),
            if (_base == Place.projects && project != null)
              _Opened(
                ValueKey(('project', project)),
                isOpen: () => c.openedProject == project,
                builder: () => _projectPage(project, pushed: true),
              ),
            if (c.place == Place.settings) ...[
              _Opened(
                const ValueKey(Place.settings),
                isOpen: () => c.place == Place.settings,
                builder: () => _settingsList(pane: false),
              ),
              if (setting != null)
                _Opened(
                  ValueKey(setting),
                  isOpen: () => this.setting.value == setting,
                  builder: () => ListenableBuilder(
                    listenable: c.settings,
                    builder: (_, _) => _settingPage(setting, pushed: true),
                  ),
                ),
            ],
            if (task != null)
              _Opened(
                ValueKey(('task', task)),
                isOpen: () => c.draft?.task.id == task,
                builder: () => _Editor(studio: this, id: task, pushed: true),
              ),
          ],
        ),
      ),
    );
  }

  static const _search = 'search';

  Widget _placeOnPhone(Place place) => switch (place) {
    Place.today || Place.settings => today(),
    Place.tasks => _taskList(room: false),
    Place.projects =>
      c.projectView == ProjectView.team
          ? _teamPage(0)
          : _projectList(pane: false),
    Place.time => time(),
    Place.assistant => assistant(),
  };

  // A page went back: by its own button, a finger or the keyboard.
  void _closed(Page<Object?> page) {
    switch (page.key) {
      case ValueKey(value: _search):
        if (_seeks) _endSearch();
      case ValueKey(value: Place.settings):
        if (c.place == Place.settings) c.navigate(_base);
      case ValueKey(value: final _Setting page):
        if (setting.value == page) setting.value = null;
      case ValueKey(value: ('project', final String id)):
        if (c.openedProject == id) c.openProject(null);
      case ValueKey(value: ('task', final String id)):
        if (c.draft?.task.id == id) c.openTask(null);
    }
  }
}

// One of a phone's pages.
class _Opened extends Page<void> {
  const _Opened(
    ValueKey<Object> key, {
    required this.isOpen,
    required this.builder,
    this.fades = false,
  }) : super(key: key);

  final bool Function() isOpen;
  final Widget Function() builder;
  final bool fades;

  @override
  Route<void> createRoute(BuildContext context) {
    Widget page(BuildContext context) => StintPane.body(
      child: _Kept(isOpen: isOpen, builder: builder),
    );
    return fades
        ? OnePageRoute.fade(settings: this, builder: page)
        : OnePageRoute(settings: this, builder: page);
  }
}

// Draws the pages again whenever the workspace is.
class _Drawn extends InheritedWidget {
  const _Drawn({required super.child});

  @override
  bool updateShouldNotify(_Drawn old) => true;
}

// A page that is seen as it last was while it goes: what it showed is closed by
// then.
class _Kept extends StatefulWidget {
  const _Kept({required this.isOpen, required this.builder});

  final bool Function() isOpen;
  final Widget Function() builder;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  Widget? _last;

  @override
  Widget build(BuildContext context) {
    context.dependOnInheritedWidgetOfExactType<_Drawn>();
    return widget.isOpen()
        ? _last = widget.builder()
        : _last ?? const SizedBox.shrink();
  }
}
