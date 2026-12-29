part of '../stint_keycap.dart';

extension _Projects on _WorkspaceState {
  /// The projects, a big key for each, or the team.
  Widget overview() => _Page(
    topBar: _barOf(
      context,
      title: w.projects,
      acts: [
        ?searchAct,
        if (context.isPhone)
          _Key(LucideIcons.plus, label: w.newProject, onPressed: newProject)
        else
          kit.button(
            context,
            w.newProject,
            newProject,
            sign: kit.sign(StudioSign.add),
          ),
      ],
      under: _Switch(
        key: projectTabs,
        open: c.projectView.index,
        onChanged: (i) => c.showProjects(ProjectView.values[i]),
        tabs: [(Text(w.projects), null), (Text(w.team), null)],
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : const _ProjectKeys(),
    ),
  );
}

/// The projects under way, a key for each; the ones delivered in a list under
/// them.
class _ProjectKeys extends StatelessWidget {
  const _ProjectKeys();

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
          spacing: KeycapSpacing.regular,
          children: [
            for (var from = 0; from < under.length; from += across)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KeycapSpacing.regular,
                  children: [
                    for (var i = from; i < from + across; i++)
                      Expanded(
                        child: i < under.length
                            ? _ProjectKey(under[i])
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            if (delivered.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: KeycapSpacing.regular),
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

/// A project at a glance on a big key: whose it is, how far, its hours, who is
/// on it, and how much in it waits for Maya.
class _ProjectKey extends StatelessWidget {
  const _ProjectKey(this.plan);

  final ProjectPlan plan;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final theme = context.keycapTheme;
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    return RawButton(
      onPressed: () => context.host.openRoom(id),
      semanticLabel: [
        c.projectName(id),
        w.stageName(plan.stage),
        w.usedOfBudget(used, plan.budget),
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) => AnimatedKeycapCap(
        decoration: keycapKeyDecoration(
          theme,
          KeycapKind.alpha,
          states,
          corner: RawCorner.medium,
          strength: KeycapStrength.half,
        ),
        // A big key is no thicker than the others.
        walls: keycapWalls(theme, 48, KeycapStrength.half),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KeycapSpacing.medium,
                children: [
                  _ProjectMark(id),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.projectName(id), style: text.title),
                        Text(c.clientName(plan.client), style: text.quiet),
                      ],
                    ),
                  ),
                  if (needs > 0) kit.badge(needs, w.waitingForYou(needs)),
                ],
              ),
              const SizedBox(height: KeycapSpacing.regular),
              Text(w.usedOfBudget(used, plan.budget), style: text.row),
              const SizedBox(height: KeycapSpacing.small),
              KeycapProgressBar(
                value: plan.budget == 0
                    ? 0
                    : (used / plan.budget).clamp(0.0, 1.0),
              ),
              const SizedBox(height: KeycapSpacing.regular),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: KeycapSpacing.medium,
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
        ),
      ),
    );
  }
}

/// The people and agents on something, one after the other; of many, the first
/// few and how many more.
class _Hands extends StatelessWidget {
  const _Hands(this.who);

  final List<String> who;

  static const _size = 28.0, _step = 24.0, _most = 5;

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
