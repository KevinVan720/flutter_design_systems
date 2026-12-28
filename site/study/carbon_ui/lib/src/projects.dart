part of '../stint_carbon.dart';

extension _Projects on _WorkspaceState {
  /// The projects or the team. On a tablet the room of the [open] one stands
  /// beside them.
  Widget overview({String? open}) => _Page(
    title: w.projects,
    acts: [?searchAct, _begins(w.newProject, newProject)],
    views: Builder(
      builder: (context) => kit.views(
        context,
        StudioViews(
          label: w.projects,
          names: [w.projects, w.team],
          open: c.projectView.index,
          onChanged: (i) => c.showProjects(ProjectView.values[i]),
        ),
        wide: true,
      ),
    ),
    body: WhenReady(
      this,
      builder: (_) => c.projectView == ProjectView.team
          ? const TeamList()
          : _ProjectTable(open: open),
    ),
  );
}

/// What the table of projects goes by.
enum _ProjectSort { name, end, used }

/// The projects under way and the ones delivered, in one table: what each is, its
/// stage, when it is due and how much of its hours is used.
class _ProjectTable extends StatefulWidget {
  const _ProjectTable({this.open});

  final String? open;

  @override
  State<_ProjectTable> createState() => _ProjectTableState();
}

class _ProjectTableState extends State<_ProjectTable> {
  /// Null while they stand in the studio's own order.
  _ProjectSort? _sort;
  bool _up = true;

  void _by(_ProjectSort sort) => setState(() {
    _up = _sort != sort || !_up;
    _sort = sort;
  });

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final plans = [
      for (final project in c.everyProject) ?c.data.plans[project.id],
    ];
    double used(ProjectPlan plan) =>
        plan.budget == 0 ? 0 : c.minutesOn(plan.project) / plan.budget;
    if (_sort case final sort?) {
      plans.sort((a, b) {
        final order = switch (sort) {
          _ProjectSort.name =>
            c.projectName(a.project).compareTo(c.projectName(b.project)),
          _ProjectSort.end => a.end.compareTo(b.end),
          _ProjectSort.used => used(a).compareTo(used(b)),
        };
        return _up ? order : -order;
      });
    }
    _Column column(String name, _ProjectSort sort) => _Column(
      name,
      sorted: _sort == sort ? _up : null,
      onSort: () => _by(sort),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = _Cells.fit(context, box.maxWidth - 32);
        // As much for the hours in every row as the longest take, for the bars to
        // end on one line.
        final hours = plans.fold(152.0, (most, plan) {
          final used = w.usedOfBudget(c.minutesOn(plan.project), plan.budget);
          final width = textWidth(context, used, context.type.bodyCompact01);
          return math.max(most, width.ceilToDouble());
        });
        Widget group(String title, Iterable<ProjectPlan> plans) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Band(title, plain: wide),
            if (wide) const _Rule(),
            _Group([
              for (final plan in plans)
                _ProjectRow(
                  plan,
                  isOpen: plan.project == widget.open,
                  wide: wide,
                  hours: hours,
                ),
            ]),
          ],
        );
        final delivered = plans.where((plan) => plan.delivered);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              _TableHead(
                _ProjectRow.shares,
                columns: [
                  column(w.name, _ProjectSort.name),
                  _Column(w.stage),
                  column(w.due, _ProjectSort.end),
                  column(w.hoursUsed, _ProjectSort.used),
                ],
              ),
            group(
              w.taskStage(Stage.working),
              plans.where((plan) => !plan.delivered),
            ),
            if (delivered.isNotEmpty) ...[
              SizedBox(height: context.isPhone ? 24 : 16),
              group(w.stageName(ProjectStage.delivered), delivered),
            ],
          ],
        );
      },
    );
  }
}

/// A project: a row of the table, or its name over the rest where there is no
/// room for columns.
class _ProjectRow extends StatelessWidget {
  const _ProjectRow(
    this.plan, {
    required this.isOpen,
    required this.wide,
    required this.hours,
  });

  final ProjectPlan plan;
  final bool isOpen, wide;

  /// How wide its hours stand at the end of the table.
  final double hours;

  static const shares = [5, 3, 2, 6];

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, id = plan.project;
    final used = c.minutesOn(id), needs = crew.needsIn(id);
    final kit = context.kit, over = used > plan.budget && !plan.delivered;
    final mark = ExcludeSemantics(
      child: _ProjectMark(id, size: wide ? 24 : 32),
    );
    final name = Row(
      spacing: 8,
      children: [
        Flexible(
          child: Text(
            c.projectName(id),
            maxLines: wide ? 1 : 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (needs > 0)
          ExcludeSemantics(child: kit.badge(needs, w.waitingForYou(needs))),
      ],
    );
    final spent = w.usedOfBudget(used, plan.budget);
    final bar = ExcludeSemantics(
      child: CarbonProgressBar(
        small: true,
        value: plan.budget == 0 ? 0 : math.min(1, used / plan.budget),
        color: over ? context.colors.supportError : null,
        semanticLabel: w.hoursUsed,
      ),
    );
    void open() => context.host.openRoom(id);
    return StintRowSemantics(
      label: [
        c.projectName(id),
        w.stageName(plan.stage),
        spent,
        if (needs > 0) w.waitingForYou(needs),
      ].join(w.listSeparator),
      onTap: open,
      child: wide
          ? CarbonListTile(
              selected: isOpen,
              showChevron: false,
              onTap: open,
              style: const CarbonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                ),
              ),
              title: _Cells(
                shares,
                cells: [
                  Row(
                    spacing: 16,
                    children: [
                      mark,
                      Expanded(child: name),
                    ],
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _StageTag(plan.stage),
                  ),
                  Text(
                    w.shortDate(plan.end),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    spacing: 16,
                    children: [
                      Expanded(child: bar),
                      SizedBox(
                        width: hours,
                        child: Text(
                          spent,
                          maxLines: 1,
                          textAlign: TextAlign.end,
                          style: context.type.bodyCompact01,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : CarbonListTile(
              selected: isOpen,
              showChevron: false,
              onTap: open,
              leading: mark,
              title: name,
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(
                    [
                      if (!plan.delivered) w.stageName(plan.stage),
                      w.shortDate(plan.end),
                      spent,
                    ].join(w.dot),
                  ),
                  if (!plan.delivered) bar,
                ],
              ),
            ),
    );
  }
}

/// A project's stage as Carbon's tag, the further on the stronger.
class _StageTag extends StatelessWidget {
  const _StageTag(this.stage);

  final ProjectStage stage;

  @override
  Widget build(BuildContext context) => CarbonTag(
    label: Text(context.words.stageName(stage)),
    type: switch (stage) {
      ProjectStage.planning => CarbonTagType.gray,
      ProjectStage.fieldwork => CarbonTagType.blue,
      ProjectStage.review => CarbonTagType.purple,
      ProjectStage.delivered => CarbonTagType.green,
    },
  );
}
