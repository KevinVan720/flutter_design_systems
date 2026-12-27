part of '../stint_one_design.dart';

extension _Projects on _WorkspaceState {
  /// The projects by client and, beside them on a wide window, the open one;
  /// or the team.
  Widget projectsPlace() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => projectNavigator.currentState?.maybePop(),
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: projectNavigator,
        onGenerateRoute: (_) => OnePageRoute<void>(
          builder: (ctx) => ListenableBuilder(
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
                      OnePageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => sideBySide
                      ? StintPane.detail(child: _projectPage(id, pushed: false))
                      : _projectPage(id, pushed: true),
                  emptyDetailBuilder: (_) => Center(
                    child: SingleChildScrollView(
                      child: Visibility(
                        visible: c.state == DataState.ready,
                        child: OneStatusView(
                          icon: OneIcons.folderOutline,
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

  Widget get _projectTabs => OneTabBar(
    key: projectTabs,
    semanticLabel: w.projects,
    expand: true,
    selectedIndex: c.projectView.index,
    onChanged: (i) => c.showProjects(ProjectView.values[i]),
    tabs: [
      OneTab(label: w.projects),
      OneTab(label: w.team),
    ],
  );

  /// The projects under their clients: a tree in a list [pane], a group of
  /// rows for each client on a phone.
  Widget _projectList({required bool pane}) => screen(
    title: w.projects,
    pane: pane,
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
                  ? OneCard(
                      style: const OneStyle(
                        padding: WidgetStatePropertyAll(EdgeInsets.all(6)),
                      ),
                      child: OneTree<String>(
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
                          OneListGroup(
                            header: Text(c.clientName(client.id)),
                            children: [
                              for (final plan in c.projectsFor(client.id))
                                OneListTile(
                                  leading: _projectIcon(plan.project),
                                  title: Text(c.projectName(plan.project)),
                                  subtitle: Text.rich(_projectLine(plan)),
                                  // In large text the row is its words'; the
                                  // project's page shows its people.
                                  trailing: large ? null : _faces(plan),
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
  Widget _faces(ProjectPlan plan) => OneAvatarGroup(
    semanticLabel: w.peopleOn(c.peopleOn(plan.project)),
    max: 3,
    size: 26,
    children: [
      for (final person in plan.members)
        OneAvatar(
          initials: _initials(c.personName(person)),
          style: OneStyle(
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
                    ? OneIconButton.plain(
                        icon: const OneIcon(OneIcons.back, weight: 2),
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
            OneStepProgress(
              steps: [
                for (final stage in ProjectStage.values) w.stageName(stage),
              ],
              current: plan.stage.index,
            ),
            if (next != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OneButton(
                  size: OneButtonSize.medium,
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
        child: OneMeter(
          value: math.min(used, plan.budget) / 60,
          max: plan.budget / 60,
          high: plan.budget * 0.9 / 60,
          optimum: 0,
          semanticLabel: w.hoursUsed,
          semanticValue: w.usedOfBudget(used, plan.budget),
        ),
      ),
      OneListGroup(
        children: [
          _BudgetRow(budget, name: w.budgetInHours),
          _dates(id, plan),
        ],
      ),
      _Section(
        title: w.hoursToDate,
        child: OneLineChart(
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
              OneHoverCard(
                key: ValueKey('person-$person'),
                card: (_) => _personFacts(person),
                child: OneListTile(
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
      OneListGroup(
        children: [
          OneListTile(
            title: Text(w.showTasks),
            subtitle: Text(w.openTaskCount(c.openTasksIn(id))),
            onTap: () => c.showProjectTasks(id),
          ),
        ],
      ),
    ];
  }

  /// When the project begins and ends; a press opens a calendar.
  Widget _dates(String id, ProjectPlan plan) {
    final names = RawWidgetsLocalizations.of(context);
    final span =
        '${names.formatMediumDate(plan.start)} – '
        '${names.formatMediumDate(plan.end)}';
    return OneListTile(
      title: Text(w.dates),
      value: large ? Text(span) : null,
      trailing: large ? null : _Now(span),
      onTap: () async {
        final to = await _pickDays(
          OneDateRange(start: plan.start, end: plan.end),
        );
        if (to != null) c.setDates(id, to.start, to.end);
      },
    );
  }

  Future<OneDateRange?> _pickDays(OneDateRange now) =>
      showOneDialog<OneDateRange>(
        context: context,
        builder: (context) {
          var to = now;
          return OneDialog(
            title: Text(w.dates),
            // Two months beside each other where there is room.
            style: wide
                ? const OneStyle(
                    maximumSize: WidgetStatePropertyAll(Size(680, 900)),
                  )
                : null,
            content: OneCalendar.range(
              cells: false,
              months: wide ? 2 : 1,
              selectedRange: now,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              currentDate: studyToday,
              onRangeChanged: (range) => to = range,
            ),
            actions: [
              OneButton(
                onPressed: () => Navigator.pop(context),
                child: Text(w.cancel),
              ),
              OneButton.primary(
                onPressed: () => Navigator.pop(context, to),
                child: Text(
                  RawWidgetsLocalizations.of(context).doneButtonLabel,
                ),
              ),
            ],
          );
        },
      );

  /// The team: each teammate's role, what they are on now and their week.
  Widget _teamPage(double place) => screen(
    title: w.projects,
    pane: PaneNotices.sideBySideAt(place),
    whole: PaneNotices.sideBySideAt(place),
    pageKey: const PageStorageKey('team'),
    slivers: (width) => [
      SliverToBoxAdapter(
        child: TabbedPage(
          place: place,
          spacing: _gap,
          listWidth: _projectListWidth(place),
          tabs: _projectTabs,
          body: dataBody(
            // It begins where the switch does, and is as wide as a page that
            // is read.
            () => Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: PaneNotices.sideBySideAt(place)
                      ? _reading
                      : double.infinity,
                ),
                child: OneListGroup(
                  children: [
                    for (final person in team)
                      OneListTile(
                        leading: face(person.id),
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
        ),
      ),
    ],
  );
}

// The hours planned: a figure at the end of a row, typed over.
class _BudgetRow extends StatefulWidget {
  const _BudgetRow(this.budget, {required this.name});
  final BudgetText budget;
  final String name;

  @override
  State<_BudgetRow> createState() => _BudgetRowState();
}

class _BudgetRowState extends State<_BudgetRow> {
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = OneTheme.of(context).colors;
    final error = widget.budget.error;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: _focus.requestFocus,
      child: OneListTile(
        title: ExcludeSemantics(child: Text(widget.name)),
        subtitle: error == null
            ? null
            : Text(error, style: TextStyle(color: colors.danger)),
        trailing: SizedBox(
          width: 84,
          child: OneTextField(
            controller: widget.budget,
            focusNode: _focus,
            semanticLabel: widget.name,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.end,
            errorText: error == null ? null : '',
            style: OneStyle(
              foregroundColor: WidgetStatePropertyAll(colors.accentInk),
              textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 15)),
            ),
            onChanged: widget.budget.changed,
          ),
        ),
      ),
    );
  }
}

OneChartSeries _series(String label, List<double> values) => OneChartSeries(
  label: label,
  points: [
    for (final (i, value) in values.indexed) OneChartPoint(i.toDouble(), value),
  ],
);
