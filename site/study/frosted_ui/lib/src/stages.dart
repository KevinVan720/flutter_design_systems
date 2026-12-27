part of '../stint_frosted.dart';

/// Tasks on a phone: one stage at a time across the whole width, its tasks by
/// when they are due. A swipe or a tab turns to the next stage. A task held
/// lifts off, and the tabs become the places to drop it; let go where it was,
/// it opens its menu.
class _Stages extends StatefulWidget {
  const _Stages();

  @override
  State<_Stages> createState() => _StagesState();
}

class _StagesState extends State<_Stages> {
  late final host = context.host;
  late final pages = PageController(initialPage: host.stage.index);

  /// The task in the air, the stage it is over, and how far it has gone.
  Task? lifted;
  Stage? over;
  double gone = 0;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void _turnTo(int page) {
    final motion = FrostedMotion.of(context);
    if (motion.base == Duration.zero) {
      pages.jumpToPage(page);
    } else {
      pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _drop(Task task, Stage stage) {
    HapticFeedback.lightImpact();
    host.moveTo(task, stage);
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, w = crew.c.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The same height with a task in the air, so nothing moves under the
        // finger.
        Stack(
          alignment: Alignment.center,
          children: [
            Visibility.maintain(
              visible: lifted == null,
              child: LayoutBuilder(
                builder: (context, box) => FrostedTabBar(
                  semanticLabel: w.stage,
                  expand: true,
                  selectedIndex: host.stage.index,
                  onChanged: _turnTo,
                  tabs: _tabs(context, box.maxWidth),
                ),
              ),
            ),
            if (lifted case final task?)
              Positioned.fill(child: _places(context, task)),
          ],
        ),
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // The pages run over the page's margins, so that a card isn't
              // cut on its way.
              Positioned(
                left: -FrostedInsets.screen.left,
                right: -FrostedInsets.screen.right,
                top: 0,
                bottom: 0,
                child: PageView(
                  controller: pages,
                  // A mouse turns the pages too.
                  scrollBehavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false,
                    dragDevices: PointerDeviceKind.values.toSet(),
                  ),
                  onPageChanged: (i) =>
                      setState(() => host.stage = Stage.values[i]),
                  children: [
                    for (final stage in Stage.values)
                      _StagePage(
                        stage,
                        key: PageStorageKey(stage),
                        rowOf: (task) => _liftable(task),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The four stages with how many tasks each has, or the stages alone where
  /// all four would not stand in [width].
  List<Widget> _tabs(BuildContext context, double width) {
    final crew = context.crew, w = context.words;
    final small = context.type.labelSmall.copyWith(
      color: context.ink.textTertiary,
    );
    final counted = [
      for (final stage in Stage.values)
        TextSpan(
          text: w.taskStage(stage),
          children: [
            TextSpan(
              text: '\u2009${w.number(crew.inStage(stage).length)}',
              style: small,
            ),
          ],
        ),
    ];
    final needed = counted.fold(
      0.0,
      (sum, tab) =>
          sum +
          2 * FrostedChromeMetrics.tabInset +
          TextPainter.computeWidth(
            text: TextSpan(style: context.type.labelLarge, children: [tab]),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          ),
    );
    return [
      for (final (i, stage) in Stage.values.indexed)
        needed <= width
            ? Text.rich(counted[i], maxLines: 1)
            : Text(w.taskStage(stage), maxLines: 1),
    ];
  }

  /// The four stages as places to let go of [task]. The one it is in takes
  /// nothing, nor does Needs you: only an agent's question puts a task there.
  Widget _places(BuildContext context, Task task) {
    final t = context.frostedTheme, own = context.crew.stageOf(task);
    bool shut(Stage stage) => stage == own || stage == Stage.needsYou;
    return Row(
      spacing: 6,
      children: [
        for (final stage in Stage.values)
          Expanded(
            child: DragTarget<Task>(
              onWillAcceptWithDetails: (_) {
                if (shut(stage)) return false;
                HapticFeedback.selectionClick();
                setState(() => over = stage);
                return true;
              },
              onLeave: (_) => setState(() => over = null),
              onAcceptWithDetails: (d) => _drop(d.data, stage),
              builder: (context, _, _) => DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: over == stage
                      ? t.colorScheme.textPrimary
                      : shut(stage)
                      ? null
                      : t.glass.fillHigh,
                  border: Border.all(
                    color: over == stage
                        ? t.colorScheme.textPrimary
                        : t.colorScheme.border,
                  ),
                ),
                child: Center(
                  child: Text(
                    context.words.taskStage(stage),
                    maxLines: 1,
                    softWrap: false,
                    style: context.type.labelMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: over == stage
                          ? t.colorScheme.background
                          : shut(stage)
                          ? t.colorScheme.textTertiary
                          : t.colorScheme.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _liftable(Task task) {
    final c = host.c;
    final row = host._record(task, c.selected);
    if (c.selecting) return row;
    return Builder(
      builder: (anchor) {
        void menu() =>
            host._openRowMenu(anchor, {task.id}, host.w.text(task.title));
        return Semantics(
          onLongPress: menu,
          child: LongPressDraggable<Task>(
            data: task,
            delay: const Duration(milliseconds: 380),
            hapticFeedbackOnStart: true,
            // It hangs under the finger: the stages over it stay in sight.
            dragAnchorStrategy: (_, _, _) => const Offset(130, -14),
            onDragStarted: () => setState(() {
              lifted = task;
              gone = 0;
            }),
            onDragUpdate: (d) => gone += d.delta.distance,
            onDragEnd: (d) {
              setState(() => lifted = over = null);
              if (!d.wasAccepted && gone < 12) menu();
            },
            feedback: SizedBox(
              width: 260,
              child: Transform.rotate(angle: -.02, child: _LiftedCard(task)),
            ),
            childWhenDragging: Opacity(opacity: .3, child: row),
            child: row,
          ),
        );
      },
    );
  }
}

/// The task under the finger.
class _LiftedCard extends StatelessWidget {
  const _LiftedCard(this.task);
  final Task task;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.colorScheme.surface,
        borderRadius: BorderRadius.circular(FrostedCorners.r18),
        border: Border.all(color: t.glass.rim),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: DefaultTextStyle(
          style: context.type.bodyMedium,
          child: _TaskCard(task, still: true),
        ),
      ),
    );
  }
}

/// One stage's tasks, the ones due first at the top.
class _StagePage extends StatefulWidget {
  const _StagePage(this.stage, {super.key, required this.rowOf});
  final Stage stage;
  final Widget Function(Task task) rowOf;

  @override
  State<_StagePage> createState() => _StagePageState();
}

class _StagePageState extends State<_StagePage> {
  /// What is done goes back a long way: the latest come first.
  static const _latest = 12;
  bool all = false;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final tasks = crew.inStage(widget.stage);
    final done = widget.stage == Stage.done;
    final shown = done && !all ? tasks.take(_latest).toList() : tasks;
    final groups = {
      for (final due in host._dueNames)
        due: [
          if (!done)
            for (final task in shown)
              if (host._dueIn(task) == due) task,
        ],
      if (done) null: shown,
    }..removeWhere((_, tasks) => tasks.isEmpty);
    final narrowed = c.filters.narrows;
    return ListView(
      padding: FrostedInsets.screen.copyWith(
        top: 16,
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (tasks.isEmpty)
          FrostedEmptyState(
            title: Text(narrowed ? w.noMatches : w.nothingHere),
            body: Text(
              narrowed
                  ? w.searchHelp
                  : switch (widget.stage) {
                      Stage.needsYou => w.noAgentWaits,
                      _ => w.holdToMove,
                    },
            ),
            actionLabel: stintText(narrowed ? w.reset : null),
            onAction: narrowed ? host.resetFilters : null,
          ),
        for (final (i, MapEntry(key: due, value: tasks))
            in groups.entries.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 14),
            child: FrostedListSection(
              title: stintText(due),
              aside: due == null ? null : Text(w.number(tasks.length)),
              hairlines: true,
              rows: [for (final task in tasks) widget.rowOf(task)],
            ),
          ),
        if (shown.length < tasks.length)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Center(
              child: FrostedButton.glass(
                onPressed: () => setState(() => all = true),
                child: Text(w.showAll(tasks.length)),
              ),
            ),
          ),
      ],
    );
  }
}
