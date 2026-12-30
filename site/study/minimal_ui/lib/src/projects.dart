part of '../stint_minimal.dart';

extension _Projects on _WorkspaceState {
  /// The projects in one table, or the team.
  Widget overview() => _Page(
    topBar: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _InBar(
          child: MinimalAppBar(
            title: w.projects,
            large: false,
            actions: [
              if (context.isPhone)
                _IconAct(
                  icon: LucideIcons.plus,
                  label: w.newProject,
                  act: newProject,
                )
              else
                MinimalButton(
                  variant: _newAct(context),
                  icon: const Icon(LucideIcons.plus),
                  onPressed: newProject,
                  child: Text(w.newProject),
                ),
              ?searchAct,
            ],
          ),
        ),
        _BarTabs(
          key: projectTabs,
          selected: c.projectView.index,
          onChanged: (i) => c.showProjects(ProjectView.values[i]),
          names: [w.projects, w.team],
        ),
      ],
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectTable(),
    ),
  );
}

/// The projects under way, a line for each, its figures in columns; the ones
/// delivered under them.
class _ProjectTable extends StatelessWidget {
  const _ProjectTable();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    if (plans.isEmpty) {
      return kit.empty(
        context,
        title: w.nothingHere,
        act: w.newProject,
        sign: StudioSign.project,
        onAct: context.host.newProject,
      );
    }
    final under = plans.where((plan) => !plan.delivered).toList();
    final delivered = plans.where((plan) => plan.delivered).toList();
    return LayoutBuilder(
      builder: (context, box) {
        final columns =
            box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
        // A stage and a date are single words: their columns are as wide as they
        // are, and the others share the rest.
        final text = kit.text(context);
        double widest(String name, Iterable<String> words) => [
          widthOfAll(context, [TextSpan(text: name)], text.quiet),
          for (final word in words)
            widthOfAll(context, [TextSpan(text: word)], text.reading),
        ].reduce(math.max).ceilToDouble();
        final own = (
          stage: widest(w.stage, [
            for (final plan in under) w.stageName(plan.stage),
          ]),
          due: widest(w.due, [for (final plan in under) w.shortDate(plan.end)]),
        );
        final names = ExcludeSemantics(
          child: _Columns(
            [
              for (final name in [
                w.name,
                w.stage,
                w.hoursSeries,
                w.due,
                w.team,
              ])
                Text(name, maxLines: 1, style: text.quiet),
            ],
            own: own,
            room: _boxed(context) ? 0 : MinimalSpacing.s8,
          ),
        );
        final lines = _Ruled([
          for (final plan in under) _ProjectLine(plan, own: own),
        ]);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: MinimalSpacing.s32,
          children: [
            if (columns && _boxed(context))
              _Boxed(head: names, child: lines)
            else if (columns)
              _Group(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [names, const _Rule(), lines],
                ),
              )
            else
              kit.list(
                context,
                rows: [for (final plan in under) ProjectRow(plan)],
              ),
            if (delivered.isNotEmpty)
              kit.list(
                context,
                title: w.stageName(ProjectStage.delivered),
                rows: [for (final plan in delivered) ProjectRow(plan)],
              ),
          ],
        );
      },
    );
  }
}

/// How wide the words of the table's stages and dates are.
typedef _OwnWidths = ({double stage, double due});

/// The five columns of the projects' table.
class _Columns extends StatelessWidget {
  const _Columns(
    this.cells, {
    required this.own,
    this.room = MinimalSpacing.s8,
  });

  final List<Widget> cells;
  final _OwnWidths own;

  /// The room over and under them.
  final double room;

  static const _flex = [32, 0, 26, 0, 24];

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: room),
    child: Row(
      spacing: MinimalSpacing.s24,
      children: [
        for (final (i, cell) in cells.indexed)
          if (switch (i) {
                1 => own.stage,
                3 => own.due,
                _ => null,
              }
              case final width?)
            SizedBox(width: width, child: cell)
          else
            Expanded(
              flex: _flex[i],
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: cell,
              ),
            ),
      ],
    ),
  );
}

/// A project at a glance: how far it is, its hours, until when, who is on it,
/// and what waits for Maya in it.
class _ProjectLine extends StatelessWidget {
  const _ProjectLine(this.plan, {required this.own});

  final ProjectPlan plan;
  final _OwnWidths own;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, text = context.kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final over = used > plan.budget;
    final share = plan.budget == 0 ? 0.0 : (used / plan.budget).clamp(0.0, 1.0);
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s12),
      row: MinimalPressable(
        onPressed: () => context.host.openRoom(id),
        semanticLabel: [
          c.projectName(id),
          w.stageName(plan.stage),
          w.usedOfBudget(used, plan.budget),
          if (needs > 0) w.waitingForYou(needs),
          teamWords(context, id),
        ].join(w.listSeparator),
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MinimalSpacing.s12,
              vertical: MinimalSpacing.s8,
            ),
            child: _Columns([
              Row(
                spacing: MinimalSpacing.s8,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: MinimalSpacing.s2,
                      children: [
                        Text(c.projectName(id), style: t.h3),
                        Facts([c.clientName(plan.client)]),
                      ],
                    ),
                  ),
                  if (needs > 0)
                    context.kit.badge(needs, w.waitingForYou(needs)),
                ],
              ),
              Text(w.stageName(plan.stage), style: text.reading),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: MinimalSpacing.s8,
                children: [
                  Text(
                    w.usedOfBudget(used, plan.budget),
                    style: over && !t.hasRed
                        ? text.late(text.small)
                        : text.small,
                  ),
                  SizedBox(
                    // Without a red, what is over is a thicker bar.
                    height: over && !t.hasRed ? 8 : 3,
                    child: ColoredBox(
                      color: t.border,
                      child: FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: share,
                        child: ColoredBox(
                          color: over
                              ? t.destructive
                              : _boxed(context)
                              ? t.colors.success
                              : t.foreground,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Text(w.shortDate(plan.end), style: text.reading),
              TeamFaces(
                ['maya', ...crew.roomOf(id).members],
                size: 24,
                gap: MinimalSpacing.s4,
                face: (who) => _Face(who, size: 24),
                more: (count) => _Face.more(count, size: 24),
              ),
            ], own: own),
          ),
        ),
      ),
    );
  }
}

/// The views of a place under its bar, on the page's own edge.
class _BarTabs extends StatelessWidget {
  const _BarTabs({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.names,
  });

  final int selected;
  final ValueChanged<int> onChanged;
  final List<String> names;

  @override
  Widget build(BuildContext context) => _OnMeasure(
    builder: (padding) => MinimalTabBar(
      selectedIndex: selected,
      onChanged: onChanged,
      padding: padding,
      tabs: [for (final name in names) Text(name)],
    ),
  );
}

/// What stands under a page's bar: its rule runs across the window, its words
/// begin where the page's do.
class _OnMeasure extends StatelessWidget {
  const _OnMeasure({required this.builder});

  final Widget Function(EdgeInsets padding) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => builder(
      MinimalInsets.gutter +
          EdgeInsets.symmetric(
            horizontal: math.max(
              0,
              (box.maxWidth - (PageColumn.widthOf(context) ?? _Page.measure)) /
                  2,
            ),
          ),
    ),
  );
}
