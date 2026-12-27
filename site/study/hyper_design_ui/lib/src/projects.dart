part of '../stint_hyper_design.dart';

extension _Projects on _WorkspaceState {
  /// The projects by client and, beside them on a wide window, the open one;
  /// or the team.
  Widget projectsPlace() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => projectNavigator.currentState?.maybePop(),
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: projectNavigator,
        onGenerateRoute: (_) => PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (ctx, _, _) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => LayoutBuilder(
              builder: (_, panes) {
                if (c.projectView == ProjectView.team) {
                  return _teamPage(panes.maxWidth);
                }
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  sideBySide: sideBySide,
                  selectedItem: c.openedProject,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openProject(null);
                  },
                  listWidth: _projectListWidth(panes.maxWidth),
                  listBuilder: (_) => sideBySide
                      ? StintPane.list(child: _projectList(pane: true))
                      : _projectList(pane: false),
                  detailRouteBuilder: (builder) =>
                      HyperPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => Center(
                    child: SingleChildScrollView(
                      child: Visibility(
                        visible: c.state == DataState.ready,
                        child: HyperStatusView(
                          icon: HyperIcons.folderOutline,
                          title: Text(w.chooseProject),
                          message: Text(w.chooseProjectHelp),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  double _projectListWidth(double place) => math.min(_listWidth, place * 0.42);

  Widget get _projectTabs => HyperTabBar(
    key: projectTabs,
    semanticLabel: w.projects,
    expand: true,
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [
      HyperTab(label: w.projects),
      HyperTab(label: w.team),
    ],
  );

  /// The projects under their clients: a tree in a list [pane], a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool pane}) => screen(
    title: w.projects,
    pane: pane,
    whole: true,
    pageKey: const PageStorageKey('projects'),
    slivers: (width) => [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _gap,
          children: [
            _projectTabs,
            dataBody(
              () => pane
                  ? HyperCard(
                      style: const HyperStyle(
                        padding: WidgetStatePropertyAll(EdgeInsets.all(6)),
                      ),
                      child: HyperTree<String>(
                        controller: projectTree.controller,
                        labelOf: projectTree.labelOf,
                        onActivate: projectTree.activate,
                        semanticLabel: w.projectsByClient,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _gap,
                      children: [
                        for (final client in c.clientsWithWork)
                          HyperListGroup(
                            header: Text(c.clientName(client.id)),
                            children: [
                              for (final plan in c.projectsFor(client.id))
                                HyperListTile(
                                  leading: _projectTile(plan.project),
                                  title: Text(c.projectName(plan.project)),
                                  subtitle: Text.rich(_projectLine(plan)),
                                  // In large text the row is its words'; the
                                  // project's page shows its people.
                                  trailing: large ? null : _faces(plan),
                                  showArrow: true,
                                  onTap: () => c.openProject(plan.project),
                                ),
                            ],
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    ],
  );

  /// The line under a project's name: its stage and its hours of the budget.
  TextSpan _projectLine(ProjectPlan plan) {
    final used = c.minutesOn(plan.project);
    return TextSpan(
      text: w.metaLine([w.stageName(plan.stage), '']),
      children: [
        TextSpan(
          text: w.usedOfBudget(used, plan.budget),
          style: used > plan.budget
              ? TextStyle(color: theme.colors.warning)
              : null,
        ),
      ],
    );
  }

  /// The people on [plan], one over the next, the lead first.
  Widget _faces(ProjectPlan plan) => HyperAvatarGroup(
    semanticLabel: w.peopleOn(c.peopleOn(plan.project)),
    max: 3,
    size: 26,
    children: [
      for (final person in plan.members)
        HyperAvatar(
          initials: _initials(c.personName(person)),
          size: 26,
          style: HyperStyle(
            backgroundColor: WidgetStatePropertyAll(_faceColors[person]),
          ),
        ),
    ],
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final type = theme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Text(c.personName(person), style: type.bodyStrong),
        Text(c.roleOf(person), style: type.secondary),
        const SizedBox(height: 6),
        Text(_nowOf(person), style: type.reading),
        Text(w.weekHours(c.weekMinutesOf(person)), style: type.secondary),
      ],
    );
  }

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };

  /// A project's page: its stage, its budget against the hours used, its
  /// dates, its hours week by week, its people and its tasks. [pushed]: a page
  /// over the list, with a way back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    // On a phone the page is a route of its own, over the list.
    listenable: Listenable.merge([c, budget]),
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      budget.showing(id);
      return LayoutBuilder(
        builder: (ctx, box) => box.maxWidth < 96
            ? const SizedBox.shrink()
            : screen(
                title: c.projectName(id),
                small: true,
                reading: true,
                pageKey: PageStorageKey('project-$id'),
                leading: pushed
                    ? HyperIconButton.plain(
                        icon: const HyperIcon(HyperIcons.back, weight: 2),
                        semanticLabel: RawWidgetsLocalizations.of(ctx)
                            .backButtonTooltip,
                        onPressed: () => c.openProject(null),
                      )
                    : null,
                slivers: (width) => [
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _gap,
                      children: _projectSections(id),
                    ),
                  ),
                ],
              ),
      );
    },
  );

  List<Widget> _projectSections(String id) {
    final plan = c.planOf(id), used = c.minutesOn(id);
    final next = plan.stage.next;
    final chart = c.chartOf(id);
    return [
      _Section(
        title: w.stage,
        end: c.clientName(plan.client),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 4),
            HyperStepProgress(
              steps: [
                for (final stage in ProjectStage.values) w.stageName(stage),
              ],
              current: plan.stage.index,
            ),
            if (next != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: HyperButton(
                  size: HyperButtonSize.medium,
                  onPressed: () => c.advanceStage(id),
                  child: Text(w.moveTo(next)),
                ),
              ),
            ],
          ],
        ),
      ),
      _Section(
        title: w.hoursUsed,
        end: w.usedOfBudget(used, plan.budget),
        over: used > plan.budget,
        child: HyperMeter(
          value: math.min(used, plan.budget) / 60,
          max: plan.budget / 60,
          high: plan.budget * 0.9 / 60,
          optimum: 0,
          semanticLabel: w.hoursUsed,
          semanticValue: w.usedOfBudget(used, plan.budget),
        ),
      ),
      StintColumns(
        minWidth: 210 * em,
        spacing: _gap,
        children: [
          HyperTextField(
            controller: budget,
            labelText: w.budgetInHours,
            keyboardType: TextInputType.number,
            errorText: budget.error,
            onChanged: budget.changed,
          ),
          HyperDateRangePicker(
            labelText: w.dates,
            value: HyperDateRange(start: plan.start, end: plan.end),
            firstDate: DateTime(2026),
            lastDate: DateTime(2027, 12, 31),
            currentDate: studyToday,
            onChanged: (range) => c.setDates(id, range.start, range.end),
          ),
        ],
      ),
      _Section(
        title: w.hoursToDate,
        child: HyperLineChart(
          height: 180,
          yIncludesZero: true,
          categories: chart.labels,
          series: [
            _series(w.hoursSeries, chart.hours),
            _series(w.budget, chart.budget),
          ],
          valueFormat: w.wholeHoursFormat,
          semanticLabel: w.hoursToDate,
          semanticSummary: w.hoursChartSummary(
            used,
            plan.budget,
            chart.labels.length,
          ),
        ),
      ),
      _Section(
        title: w.team,
        rows: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, person) in plan.members.indexed)
              HyperHoverCard(
                key: ValueKey('person-$person'),
                card: (_) => _personFacts(person),
                child: HyperListTile(
                  leading: face(person),
                  title: Text(c.personName(person)),
                  subtitle: Text(
                    i == 0
                        ? w.metaLine([c.roleOf(person), w.lead])
                        : c.roleOf(person),
                  ),
                ),
              ),
          ],
        ),
      ),
      HyperListGroup(
        children: [
          HyperListTile(
            title: Text(w.showTasks),
            subtitle: Text(w.openTaskCount(c.openTasksIn(id))),
            showArrow: true,
            onTap: () => c.showProjectTasks(id),
          ),
        ],
      ),
    ];
  }

  /// The team: each teammate's role, what they are on now and their week.
  Widget _teamPage(double place) => screen(
    title: w.projects,
    pane: PaneNotices.sideBySideAt(place),
    whole: true,
    pageKey: const PageStorageKey('team'),
    slivers: (width) => [
      SliverToBoxAdapter(
        child: TabbedPage(
          place: place,
          spacing: _gap,
          listWidth: _projectListWidth(place),
          tabs: _projectTabs,
          body: dataBody(
            // It begins where the tabs do, and is as wide as a page.
            () => Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: hyperPageWidth),
                child: HyperListGroup(
                  children: [
                    for (final person in team)
                      HyperListTile(
                        leading: face(person.id),
                        title: Text(c.personName(person.id)),
                        // In large text the hours stand under the words.
                        subtitle: Text(
                          [
                            c.roleOf(person.id),
                            _nowOf(person.id),
                            if (large) w.duration(c.weekMinutesOf(person.id)),
                          ].join('\n'),
                        ),
                        trailing: large
                            ? null
                            : Text(w.duration(c.weekMinutesOf(person.id))),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

HyperChartSeries _series(String label, List<double> values) => HyperChartSeries(
  label: label,
  points: [
    for (final (i, value) in values.indexed)
      HyperChartPoint(i.toDouble(), value),
  ],
);
