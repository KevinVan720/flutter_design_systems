part of '../stint_brutal.dart';

extension _Projects on _WorkspaceState {
  /// The projects, a cell of the sheet for each, or the team.
  Widget overview() => _Page(
    topBar: _barOf(
      context,
      title: w.projects,
      acts: [
        ?searchAct,
        if (context.isPhone)
          _Sign(LucideIcons.plus, label: w.newProject, onPressed: newProject)
        else
          kit.button(
            context,
            w.newProject,
            newProject,
            sign: kit.sign(StudioSign.add),
          ),
      ],
      under: _Tabs(
        key: projectTabs,
        open: c.projectView.index,
        onChanged: (i) => c.showProjects(ProjectView.values[i]),
        tabs: [(w.projects, null, null), (w.team, null, null)],
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectCells(),
    ),
  );
}

/// The projects under way, a cell for each; the ones delivered in rows under
/// them.
class _ProjectCells extends StatelessWidget {
  const _ProjectCells();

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
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: context.sheet.cut ? BrutalSpacing.large : 0,
        children: [
          _Grid(
            across:
                (box.maxWidth ~/
                        (300 * MediaQuery.textScalerOf(context).scale(1)))
                    .clamp(1, 3),
            [for (final plan in under) _ProjectCell(plan)],
          ),
          if (delivered.isNotEmpty)
            kit.list(
              context,
              title: w.stageName(ProjectStage.delivered),
              rows: [for (final plan in delivered) ProjectRow(plan)],
            ),
        ],
      ),
    );
  }
}

/// A project at a glance: whose it is, how far, its hours, who is on it. Its
/// cell is on the colour while something in it waits for Maya.
class _ProjectCell extends StatelessWidget {
  const _ProjectCell(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.sheet, page = context.brutalTheme;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final cell = _PressCell(
      piece: true,
      ground: needs > 0 ? _Ground.waits : _Ground.paper,
      label: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      onPressed: () => context.host.openRoom(id),
      child: Builder(
        builder: (context) {
          final text = kit.text(context);
          final theme = context.brutalTheme, colors = theme.colors;
          return Padding(
            padding: kit.room(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: BrutalSpacing.medium,
                  children: [
                    Expanded(
                      child: Text(
                        c.projectName(id),
                        style: theme.textTheme.headline,
                      ),
                    ),
                    if (needs > 0)
                      _Count(needs, label: '')
                    else
                      Icon(_signOf(context, id), size: 24),
                  ],
                ),
                const SizedBox(height: BrutalSpacing.tight),
                Text(
                  needs > 0
                      ? w.waitingForYou(needs)
                      : c.clientName(plan.client),
                  style: needs > 0 ? text.name : text.quiet,
                ),
                const SizedBox(height: BrutalSpacing.extraLarge),
                const Spacer(),
                Text(w.usedOfBudget(used, plan.budget), style: text.row),
                const SizedBox(height: BrutalSpacing.small),
                BrutalProgressBar(
                  value: plan.budget == 0
                      ? 0
                      : (used / plan.budget).clamp(0.0, 1.0),
                  color: colors.foreground,
                ),
                const SizedBox(height: BrutalSpacing.regular),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: BrutalSpacing.medium,
                  children: [
                    Expanded(
                      child: Text(
                        '${w.stageName(plan.stage)}\n'
                        '${w.due} ${w.shortDate(plan.end)}',
                        style: text.quiet,
                      ),
                    ),
                    _Hands(['maya', ...crew.roomOf(id).members]),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    return kit.cut
        ? BrutalSurface(
            clipBehavior: Clip.antiAlias,
            decoration: BrutalSurfaceDecoration(
              fill: page.colors.surface,
              border: page.ruleColor,
              foreground: page.colors.foreground,
              shadow: page.shadowColor,
            ),
            child: cell,
          )
        : cell;
  }
}

/// The people and agents on something, one after the other; of many, the first
/// few and how many more.
class _Hands extends StatelessWidget {
  const _Hands(this.who);

  final List<String> who;

  static const _size = 28.0, _step = 26.0, _most = 5;

  @override
  Widget build(BuildContext context) {
    final shown = who.length > _most ? who.take(_most - 1).toList() : who;
    final more = who.length - shown.length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        SizedBox(
          width: _size + _step * (shown.length - 1),
          height: _size,
          child: Stack(
            children: [
              // The first lies over the next.
              for (final (i, one) in shown.indexed.toList().reversed)
                PositionedDirectional(
                  start: i * _step,
                  child: _Face(one, size: _size),
                ),
            ],
          ),
        ),
        if (more > 0)
          Text(
            '+${context.words.number(more)}',
            style: context.kit
                .text(context)
                .small
                .copyWith(color: DefaultTextStyle.of(context).style.color),
          ),
      ],
    );
  }
}
