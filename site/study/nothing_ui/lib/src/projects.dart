part of '../stint_nothing.dart';

extension _Projects on _WorkspaceState {
  /// The projects as squares, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [?searchAct],
    under: kit.views(
      context,
      StudioViews(
        label: w.projects,
        names: [w.projects, w.team],
        open: c.projectView.index,
        onChanged: (i) => c.showProjects(ProjectView.values[i]),
      ),
      wide: true,
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectSquares(),
    ),
  );
}

/// The projects under way, a square for each and one to begin another; the ones
/// delivered under them.
class _ProjectSquares extends StatelessWidget {
  const _ProjectSquares();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    final delivered = plans.where((plan) => plan.delivered).toList();
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          _Grid(
            across: largeText(context)
                ? (box.maxWidth ~/ 380).clamp(1, 3)
                : box.maxWidth >= 640
                ? 4
                : 2,
            children: [
              for (final plan in plans)
                if (!plan.delivered) _ProjectSquare(plan),
              _Tile(
                picture: const _Disc(NothingIcons.add),
                title: w.newProject,
                label: w.newProject,
                onPressed: context.host.newProject,
              ),
            ],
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

/// A project at a glance: whose it is, its hours as a line of dots, when it is
/// due, and how much in it waits for Maya.
class _ProjectSquare extends StatelessWidget {
  const _ProjectSquare(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    return _Tile(
      picture: _Disc(_projectIcon(context, id)),
      corner: needs == 0
          ? null
          : NothingBadge(label: w.number(needs), tone: NothingTone.danger),
      title: c.projectName(id),
      facts: '${w.stageName(plan.stage)}${w.dot}${w.shortDate(plan.end)}',
      under: _DotLine(plan.budget == 0 ? 0 : used / plan.budget),
      label: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      onPressed: () => context.host.openRoom(id),
    );
  }
}

/// A sign on a grey disc.
class _Disc extends StatelessWidget {
  const _Disc(this.icon, {this.size = 44});

  final NothingIconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: NothingSurface(
      face: NothingFace(
        fill: context.colors.disc,
        radius: math.min(size / 2, context.look.corners.control),
      ),
      child: Center(
        child: NothingIcon(
          icon,
          size: size * .5,
          applyTextScaling: false,
          color: context.colors.ink,
        ),
      ),
    ),
  );
}
