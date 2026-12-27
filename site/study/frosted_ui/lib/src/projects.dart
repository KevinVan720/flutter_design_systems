part of '../stint_frosted.dart';

extension _Projects on _WorkspaceState {
  /// Projects: each project is a room, and the overview shows them all.
  Widget projectsPlace() => roomsPlace(this, overview: _overview);

  /// The place's two views, under its bar.
  Widget get _projectTabs => FrostedTabBar(
    key: projectTabs,
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    semanticLabel: w.projects,
    expand: context.isPhone,
    tabs: [Text(w.projects), Text(w.team)],
  );

  /// The projects by client, or the team.
  Widget _overview() {
    final team = c.projectView == ProjectView.team;
    return page(
      w.projects,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: context.isPhone ? double.infinity : null,
              child: _projectTabs,
            ),
          ),
          WhenReady(
            this,
            builder: (_) => team ? const TeamList() : const _ProjectCards(),
          ),
        ],
      ),
      actions: [
        if (context.isPhone)
          _IconAct(icon: LucideIcons.plus, label: w.newProject, act: newProject)
        else
          FrostedButton.glass(
            icon: const Icon(LucideIcons.plus),
            onPressed: newProject,
            child: Text(w.newProject),
          ),
        ?searchAct,
      ],
    );
  }
}

/// The projects under way, a card for each or a row on a phone; the ones
/// delivered fold away.
class _ProjectCards extends StatelessWidget {
  const _ProjectCards();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    final under = [
      for (final plan in plans)
        if (!plan.delivered) plan,
    ];
    final delivered = [
      for (final plan in plans)
        if (plan.delivered) plan,
    ];
    if (plans.isEmpty) {
      return FrostedEmptyState(
        title: Text(w.nothingHere),
        actionLabel: Text(w.newProject),
        onAction: context.host.newProject,
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        const gap = 16.0;
        final across = width >= 960
            ? 3
            : width >= 640
            ? 2
            : 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            if (across == 1)
              FrostedListSection(
                hairlines: true,
                rows: [for (final plan in under) _ProjectRow(plan)],
              )
            else
              Column(
                spacing: gap,
                children: [
                  for (var i = 0; i < under.length; i += across)
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: gap,
                        children: [
                          for (var j = i; j < i + across; j++)
                            Expanded(
                              child: j < under.length
                                  ? _ProjectCard(under[j])
                                  : const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            if (delivered.isNotEmpty)
              FrostedListSection(
                title: Text(w.stageName(ProjectStage.delivered)),
                hairlines: true,
                rows: [for (final plan in delivered) _ProjectRow(plan)],
              ),
          ],
        );
      },
    );
  }
}

/// A project at a glance: how far it is, its hours, who is on it, and what
/// waits for Maya in it.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard(this.plan);
  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id);
    final needs = crew.needsIn(id);
    return FrostedCard(
      onPressed: () => context.host.openRoom(id),
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            spacing: 14,
            children: [
              _ProjectMark(id),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.projectName(id), style: context.type.titleLarge),
                    Facts([c.clientName(plan.client)]),
                  ],
                ),
              ),
              if (needs > 0) FrostedBadge(needs, label: w.waitingForYou(needs)),
            ],
          ),
          Facts([
            w.stageName(plan.stage),
            w.untilDay(plan.end),
            w.openTaskCount(c.openTasksIn(id)),
          ]),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              FrostedMeter(
                plan.budget == 0 ? 0 : used / plan.budget,
                hue: _signOf(context, id).$2,
                over: used > plan.budget,
                label: w.usedOfBudget(used, plan.budget),
              ),
              Facts([w.usedOfBudget(used, plan.budget)]),
            ],
          ),
          _Crowd(crew.roomOf(id).members),
        ],
      ),
    );
  }
}

/// The people and agents on something, side by side.
class _Crowd extends StatelessWidget {
  const _Crowd(this.members);
  final List<String> members;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final id in ['maya', ...members]) _Face(id, size: 28),
      ],
    ),
  );
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow(this.plan);
  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final unread = crew.roomOf(id).unread;
    return FrostedListTile(
      leading: _ProjectMark(id, small: true),
      title: Text(c.projectName(id)),
      meta: Text(
        w.metaLine([
          if (plan.delivered)
            w.shortDate(plan.end)
          else
            w.stageName(plan.stage),
          w.usedOfBudget(c.minutesOn(id), plan.budget),
        ]),
      ),
      trailing: unread > 0
          ? FrostedBadge(unread, label: w.unreadCount(unread))
          : null,
      onPressed: () => context.host.openRoom(id),
    );
  }
}
