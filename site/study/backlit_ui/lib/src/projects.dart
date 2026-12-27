part of '../stint_backlit.dart';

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
                  listWidth: _listWidth,
                  listBuilder: (_) => sideBySide
                      ? StintPane.list(child: _projectList(tree: true))
                      : _projectList(tree: false),
                  detailRouteBuilder: (builder) =>
                      BacklitPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => _centred(
                    Visibility(
                      visible: c.state == DataState.ready,
                      child: BacklitStatusView(
                        icon: BacklitIcons.folder,
                        title: Text(w.chooseProject),
                        message: Text(w.chooseProjectHelp),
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

  Widget get _projectTabs => BacklitTabBar(
    key: projectTabs,
    semanticLabel: w.projects,
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [
      BacklitTab(label: w.projects),
      BacklitTab(label: w.team),
    ],
  );

  /// The projects under their clients: a tree on a wide window, a section of
  /// rows for each client on a phone.
  Widget _projectList({required bool tree}) => screen(
    w.projects,
    actions: [command],
    (width) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 28,
      children: [
        _projectTabs,
        dataBody(
          () => tree
              ? _Outset(
                  start: _row,
                  end: _row,
                  child: BacklitTree<String>(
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
                      _Section(
                        title: c.clientName(client.id),
                        rows: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final plan in c.projectsFor(client.id))
                              BacklitListTile(
                                title: Text(c.projectName(plan.project)),
                                subtitle: Text(_projectLine(plan)),
                                // In large text the row is its words'; the
                                // project's page shows its people.
                                trailing: large ? null : _faces(plan, most: 3),
                                onTap: () => c.openProject(plan.project),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ],
    ),
  );

  /// The line under a project's name: its stage and its hours of the budget.
  String _projectLine(ProjectPlan plan) => w.metaLine([
    w.stageName(plan.stage),
    w.usedOfBudget(c.minutesOn(plan.project), plan.budget),
  ]);

  /// The people on [plan], one over the next, the lead first.
  Widget _faces(ProjectPlan plan, {int most = 4}) => BacklitAvatarGroup(
    semanticLabel: w.peopleOn(c.peopleOn(plan.project)),
    max: most,
    size: 28,
    children: [
      for (final person in plan.members)
        BacklitAvatar(initials: _initials(c.personName(person)), size: 28),
    ],
  );

  /// Who [person] is, what they are on now and their week so far.
  Widget _personFacts(String person) {
    final type = theme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Text(c.personName(person), style: type.bodyStrong),
        Text(c.roleOf(person), style: type.secondary),
        const SizedBox(height: 4),
        Text(_nowOf(person), style: type.body),
        Text(w.weekHours(c.weekMinutesOf(person)), style: type.secondary),
      ],
    );
  }

  /// What [person] is on now.
  String _nowOf(String person) => switch (c.currentTask(person)) {
    final task? => w.nowOn(w.text(task.title)),
    null => w.noTimerRunning,
  };

  /// A project's page: its client and stage, its budget against the hours
  /// used, its dates, its hours week by week, its people and its tasks.
  /// [pushed]: a page over the list, with an arrow back to it.
  Widget _projectPage(String id, {required bool pushed}) => ListenableBuilder(
    // On a phone the page is a route of its own, over the list.
    listenable: Listenable.merge([c, budget]),
    builder: (ctx, _) {
      if (c.data.plans[id] == null) return const SizedBox.shrink();
      budget.showing(id);
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) c.openProject(null);
        },
        child: LayoutBuilder(
          builder: (ctx, box) {
            if (box.maxWidth < 96) return const SizedBox.shrink();
            final width = math.min(box.maxWidth - 2 * margin, _reading);
            final side = (box.maxWidth - width) / 2;
            final pad = MediaQuery.paddingOf(ctx);
            return ListView(
              key: PageStorageKey('project-$id'),
              padding: EdgeInsets.fromLTRB(
                side,
                pad.top + (phone ? 8 : 24),
                side,
                pad.bottom + 32,
              ),
              children: [
                _PageHead(
                  title: c.projectName(id),
                  pushed: pushed,
                  onClose: () => c.openProject(null),
                ),
                const SizedBox(height: 12),
                ..._projectSections(id, width),
              ],
            );
          },
        ),
      );
    },
  );

  List<Widget> _projectSections(String id, double width) {
    final plan = c.planOf(id), used = c.minutesOn(id);
    final type = theme.textTheme;
    final next = plan.stage.next;
    final chart = c.chartOf(id);
    final sections = [
      _Section(
        title: w.brief,
        child: Text(c.briefOf(id), style: type.reading),
      ),
      _Section(
        title: w.stage,
        aside: c.clientName(plan.client),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BacklitStepProgress(
              steps: [
                for (final stage in ProjectStage.values) w.stageName(stage),
              ],
              current: plan.stage.index,
            ),
            if (next != null) ...[
              const SizedBox(height: 16),
              BacklitButton(
                onPressed: () => c.advanceStage(id),
                child: Text(w.moveTo(next)),
              ),
            ],
          ],
        ),
      ),
      _Section(
        title: w.hoursUsed,
        aside: w.usedOfBudget(used, plan.budget),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 18,
          children: [
            BacklitMeter(
              value: math.min(used, plan.budget) / 60,
              max: plan.budget / 60,
              high: plan.budget * 0.9 / 60,
              optimum: 0,
              semanticLabel: w.hoursUsed,
              semanticValue: w.usedOfBudget(used, plan.budget),
            ),
            StintColumns(
              minWidth: 210,
              spacing: 28,
              children: [
                BacklitTextField(
                  controller: budget,
                  labelText: w.budgetInHours,
                  keyboardType: TextInputType.number,
                  errorText: budget.error,
                  onChanged: budget.changed,
                ),
                BacklitDateRangePicker(
                  labelText: w.dates,
                  value: BacklitDateRange(start: plan.start, end: plan.end),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027, 12, 31),
                  currentDate: studyToday,
                  onChanged: (range) => c.setDates(id, range.start, range.end),
                ),
              ],
            ),
          ],
        ),
      ),
      _Section(
        title: w.hoursToDate,
        child: BacklitAreaChart(
          height: 180,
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
              BacklitHoverCard(
                key: ValueKey('person-$person'),
                card: (_) => _personFacts(person),
                child: BacklitListTile(
                  leading: BacklitAvatar(
                    initials: _initials(c.personName(person)),
                    size: 30,
                  ),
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
      _Section(
        title: w.tasks,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Text(w.openTaskCount(c.openTasksIn(id)), style: type.body),
            BacklitButton(
              onPressed: () => c.showProjectTasks(id),
              child: Text(w.showTasks),
            ),
          ],
        ),
      ),
    ];
    return [
      for (final (i, section) in sections.indexed) ...[
        if (i > 0) const SizedBox(height: _gap),
        section,
      ],
    ];
  }

  /// The team: each teammate's role, what they are on now and their week.
  Widget _teamPage(double place) => screen(
    w.projects,
    actions: [command],
    (width) => TabbedPage(
      place: place,
      spacing: 28,
      measure: _reading,
      listWidth: _listWidth,
      tabs: _projectTabs,
      body: dataBody(
        () => _Outset(
          start: _row,
          end: _row,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final person in team)
                BacklitListTile(
                  leading: BacklitAvatar(
                    initials: _initials(c.personName(person.id)),
                    // Only the timer that runs here is lit.
                    active: person.id == 'maya' && c.data.timer != null,
                  ),
                  title: Text(c.personName(person.id)),
                  subtitle: Text(
                    '${c.roleOf(person.id)}\n${_nowOf(person.id)}',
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
    measure: math.max(0, place - 2 * margin),
  );
}

BacklitChartSeries _series(String label, List<double> values) =>
    BacklitChartSeries(
      label: label,
      points: [
        for (final (i, value) in values.indexed)
          BacklitChartPoint(i.toDouble(), value),
      ],
    );
