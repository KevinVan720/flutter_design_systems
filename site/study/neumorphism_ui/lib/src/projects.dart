part of '../stint_neumorphism.dart';

extension _Projects on _WorkspaceState {
  /// The projects, a dial of its hours for each, or the team.
  Widget overview() => _Page(
    bar: _Bar(
      title: w.projects,
      acts: [
        ?searchAct,
        // A phone begins one in its bar.
        if (!context.isPhone)
          kit.button(
            context,
            w.newProject,
            newProject,
            sign: kit.sign(StudioSign.add),
          ),
      ],
      under: _Views(
        key: projectTabs,
        StudioViews(
          label: w.projects,
          names: [w.projects, w.team],
          open: c.projectView.index,
          onChanged: (i) => c.showProjects(ProjectView.values[i]),
        ),
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectPieces(),
    ),
  );
}

/// The projects under way, each out of the sheet; the ones delivered level with
/// it under them.
class _ProjectPieces extends StatelessWidget {
  const _ProjectPieces();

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
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final across = (box.maxWidth ~/ (300 * scale)).clamp(1, 3);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            for (var from = 0; from < under.length; from += across)
              StintColumns(
                minWidth: 1,
                spacing: 24,
                children: [
                  for (var i = from; i < from + across; i++)
                    i < under.length
                        ? _ProjectPiece(under[i])
                        : const SizedBox.shrink(),
                ],
              ),
            if (delivered.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: kit.list(
                  context,
                  title: w.stageName(ProjectStage.delivered),
                  rows: [for (final plan in delivered) ProjectRow(plan)],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// A project at a glance: its hours on a dial that ends at its budget, whose it
/// is, how far, who is on it, and how much in it waits for Maya.
class _ProjectPiece extends StatelessWidget {
  const _ProjectPiece(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final theme = context.plaster, colors = theme.colors;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final over = used > plan.budget;
    return _Shaped(
      _Relief.out,
      child: NeumorphicTap(
        radius: theme.shapes.slab,
        onPressed: () => context.host.openRoom(id),
        semanticLabel: [
          c.projectName(id),
          c.clientName(plan.client),
          w.usedOfBudget(used, plan.budget),
          w.stageName(plan.stage),
          '${w.due} ${w.shortDate(plan.end)}',
          if (needs > 0) w.waitingForYou(needs),
        ].join(w.listSeparator),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Icon(
                    _signOf(context, id),
                    size: 22,
                    color: colors.textSecondary,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.projectName(id), style: text.title),
                        Text(c.clientName(plan.client), style: text.quiet),
                      ],
                    ),
                  ),
                  if (needs > 0) _Count(needs),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: _Dial(
                  size: 168,
                  now: over ? plan.budget / 60 : null,
                  value: used / 60,
                  max: math.max(used, plan.budget) / 60,
                  figure: w.duration((used / 60).round() * 60),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                w.usedOfBudget(used, plan.budget),
                textAlign: TextAlign.center,
                style: text.quiet.copyWith(color: over ? colors.danger : null),
              ),
              const SizedBox(height: 24),
              const _Rule(),
              const SizedBox(height: 14),
              // Where a name has no room beside them, the faces go under it.
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.stageName(plan.stage), style: text.row),
                      Text(
                        '${w.due} ${w.shortDate(plan.end)}',
                        style: text.quiet,
                      ),
                    ],
                  ),
                  _Hands(['maya', ...crew.roomOf(id).members]),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The people and agents on something, side by side; of many, the first few and
/// how many more.
class _Hands extends StatelessWidget {
  const _Hands(this.who);

  final List<String> who;

  static const _most = 4;

  @override
  Widget build(BuildContext context) {
    final shown = who.length > _most ? who.take(_most - 1).toList() : who;
    final more = who.length - shown.length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        for (final one in shown) _Face(one, size: 28),
        if (more > 0)
          Text(
            '+${context.words.number(more)}',
            style: context.kit.text(context).small,
          ),
      ],
    );
  }
}
