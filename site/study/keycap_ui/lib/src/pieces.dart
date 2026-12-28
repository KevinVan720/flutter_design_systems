part of '../stint_keycap.dart';

/// Where a row stands: on the page of a list or of a card, or on the case
/// itself, where it brings a page of its own.
enum _Ground { list, card, desk }

class _On extends InheritedWidget {
  const _On(this.ground, {required super.child});

  final _Ground ground;

  static _Ground of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_On>()?.ground ?? _Ground.desk;

  @override
  bool updateShouldNotify(_On oldWidget) => ground != oldWidget.ground;
}

/// Round a key: on a card it sits in a socket, whose edge is the one that ends
/// where the words over and under it do.
class _Socket extends StatelessWidget {
  const _Socket({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _On.of(context) == _Ground.desk
      ? child
      : Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: KeycapSpacing.hairline,
          ),
          child: child,
        );
}

/// A title over a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => Row(
    spacing: KeycapSpacing.small,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: context.kit.text(context).title),
        ),
      ),
      if (end case final end?)
        DefaultTextStyle.merge(
          style: context.kit.text(context).quiet,
          child: end,
        ),
    ],
  );
}

/// The board: four wells, a key in them for each task, to be pulled off and set
/// elsewhere.
class _Board extends StatelessWidget {
  const _Board({
    required this.label,
    required this.columns,
    required this.canMove,
    required this.onMove,
    required this.onOpen,
    required this.card,
  });

  final String label;
  final List<RawBoardColumn<Task>> columns;
  final bool Function(RawBoardMove<Task> move) canMove;
  final ValueChanged<RawBoardMove<Task>> onMove;
  final ValueChanged<Task> onOpen;
  final Widget Function(Task task) card;

  static const _least = 248.0, _gaps = 3 * KeycapSpacing.medium;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Where the wells don't all fit, they go on to the window's edges.
      final over = box.maxWidth < 4 * _least + _gaps
          ? _Page.marginOf(context)
          : 0.0;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -over,
            right: -over,
            top: 0,
            bottom: 0,
            child: KeycapBoard<Task>(
              padding: EdgeInsets.symmetric(horizontal: over),
              semanticLabel: label,
              columns: columns,
              columnWidth: math.max(
                _least,
                ((box.maxWidth - _gaps) / 4).floorToDouble(),
              ),
              keyOf: (task) => task.id,
              labelOf: (task) => context.words.text(task.title),
              canMove: canMove,
              onMove: onMove,
              onActivate: onOpen,
              itemBuilder: (context, task) => card(task),
            ),
          ),
        ],
      );
    },
  );
}

/// The hours of a few days: for each a stack of keycaps, one to an hour, and a
/// lower one for what is left over. Today's are in the colour.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 132,
    this.figures = false,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  /// Whether each day's hours are written over its stack.
  final bool figures;

  static const _wide = 36.0, _gap = 2.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.keycapTheme, c = theme.colors, w = context.words;
    final text = context.kit.text(context);
    final most = (minutes.fold(0, math.max) / 60).ceil().clamp(4, 24);
    return Semantics(
      container: true,
      label: [
        label,
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      excludeSemantics: true,
      child: SizedBox(
        height:
            height * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, name) in names.indexed)
              Expanded(
                child: Column(
                  spacing: 6,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (_, box) => _stack(
                          theme,
                          minutes[i],
                          cap: math.min(
                            30,
                            ((box.maxHeight - (figures ? 28 : 0)) / most - _gap)
                                .floorToDouble(),
                          ),
                          color: keycapSeriesCap(c, i == today ? 0 : 2, null),
                          figure: figures && minutes[i] > 0
                              ? Text(
                                  w.chartHours(minutes[i] / 60),
                                  maxLines: 1,
                                  softWrap: false,
                                  textAlign: TextAlign.center,
                                  style: text.small,
                                )
                              : null,
                        ),
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      style: i == today
                          ? text.small.copyWith(color: c.text)
                          : text.small,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _stack(
    KeycapThemeData theme,
    int minutes, {
    required double cap,
    required KeycapCapColors color,
    Widget? figure,
  }) {
    Widget key(double height) => SizedBox(
      height: height,
      child: KeycapCap(
        decoration: keycapSeriesFace(theme, color, picked: false),
        walls: theme.profile.walls(height),
      ),
    );
    final over = minutes % 60;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.tight),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _wide),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            if (figure != null)
              Padding(padding: const EdgeInsets.only(bottom: 3), child: figure),
            if (over > 0) key(math.max(6, cap * over / 60)),
            for (var hour = 0; hour < minutes ~/ 60; hour++) key(cap),
          ],
        ),
      ),
    );
  }
}
