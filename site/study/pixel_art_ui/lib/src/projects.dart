part of '../stint_pixel_art.dart';

extension _Projects on _WorkspaceState {
  /// The projects as levels, or the team.
  Widget overview() => _Page(
    title: w.projects,
    acts: [
      if (context.isPhone)
        _IconAct(icon: PixelIcons.add, label: w.newProject, act: newProject)
      else
        kit.button(
          context,
          w.newProject,
          newProject,
          sign: kit.sign(StudioSign.add),
        ),
      ?searchAct,
    ],
    views: PixelTabBar(
      key: projectTabs,
      semanticLabel: w.projects,
      expand: context.isPhone,
      selectedIndex: c.projectView.index,
      onChanged: (i) => c.showProjects(ProjectView.values[i]),
      tabs: [
        for (final name in [w.projects, w.team]) PixelTab(label: Text(name)),
      ],
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _Levels(),
    ),
  );
}

/// The projects under way, each as a level with how far it is, the ones
/// delivered in a list under them.
class _Levels extends StatelessWidget {
  const _Levels();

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
        final grid = context.grid;
        final width = box.maxWidth / StintTextSize.of(context);
        final across = math.min(
          under.length,
          width >= 840
              ? 3
              : width >= 560
              ? 2
              : 1,
        );
        final gap = grid.art(8);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: grid.art(11),
          children: [
            for (var i = 0; i < under.length; i += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: gap,
                  children: [
                    for (var j = i; j < i + across; j++)
                      SizedBox(
                        width: grid.art(
                          (grid.floor(box.maxWidth) - 8 * (across - 1)) ~/
                              across,
                        ),
                        child: j < under.length
                            ? _Level(under[j], short: width / across < 260)
                            : null,
                      ),
                  ],
                ),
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

/// A project as a level: its emblem and its name, how much of its hours is spent
/// in blocks, and who is on it.
class _Level extends StatelessWidget {
  const _Level(this.plan, {required this.short});

  final ProjectPlan plan;

  /// Whether its line is too short for its name beside its emblem.
  final bool short;

  @override
  Widget build(BuildContext context) {
    final t = context.px, text = context.kit.text(context);
    final grid = context.grid;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final name = c.projectName(id), over = used > plan.budget;
    final names = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _set(name, t.textTheme.title),
        const PixelGapY(1),
        _set(
          [c.clientName(plan.client), w.stageName(plan.stage)].join(w.dot),
          text.quiet,
        ),
      ],
    );
    return PixelCard(
      padding: 8,
      onTap: () => context.host.openRoom(id),
      semanticLabel: [
        name,
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
        teamWords(context, id),
      ].join(w.listSeparator),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (short) ...[
            Row(
              children: [
                _Emblem(id, art: 26),
                const Spacer(),
                if (needs > 0) _Count(needs),
              ],
            ),
            const PixelGapY(4),
            names,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Emblem(id, art: 26),
                const PixelGapX(6),
                Expanded(child: names),
                if (needs > 0) _Count(needs),
              ],
            ),
          const PixelGapY(8),
          ExcludeSemantics(
            child: PixelMeter(
              value: (used / math.max(1, plan.budget)).clamp(0, 1),
              // Over its hours, its blocks warn.
              low: over ? .5 : null,
              high: over ? .9 : null,
              optimum: over ? .1 : null,
            ),
          ),
          const PixelGapY(3),
          _set(
            w.usedOfBudget(used, plan.budget),
            over ? text.quiet.copyWith(color: text.bad) : text.quiet,
          ),
          const PixelGapY(8),
          TeamFaces(
            ['maya', ...crew.roomOf(id).members],
            size: grid.art(18),
            gap: grid.art(2),
            face: (who) => _Face(who, size: grid.art(18)),
            more: (count) => _Face.more(count, size: grid.art(18)),
          ),
        ],
      ),
    );
  }
}
