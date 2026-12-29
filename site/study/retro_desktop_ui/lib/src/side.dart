part of '../stint_retro_desktop.dart';

/// The studio's own window: its places, its projects and whom Maya writes to.
/// The agents are in the menu bar.
class _SideList extends StatelessWidget {
  const _SideList();

  /// As wide as its longest name needs beside a count, within reason: a page
  /// takes what a window leaves it.
  static double widthOf(BuildContext context) {
    final crew = context.crew, c = crew.c;
    final longest = [
      for (final name in [
        for (final project in c.projects) c.projectName(project.id),
        for (final talk in crew.chats) crew.titleOf(talk),
        c.words.allProjects,
      ])
        widthOfAll(context, [TextSpan(text: name)], context.desk.textTheme.row),
    ].reduce(math.max);
    final large = MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);
    // The window's frame, a row's margins, its mark, the gaps and a count.
    return (longest + 32 + 2 * _SideRow.inset + 24 + 2 * 10 + 26)
        .clamp(236.0 * large, 300.0 * large)
        .ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final t = context.desk, needs = crew.needs.length;
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(_SideRow.inset, 10, 2, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: t.textTheme.chrome.copyWith(
                  color: t.colors.textSecondary,
                ),
              ),
            ),
          ),
          _IconAct(icon: LucideIcons.plus, label: add, act: act, bare: true),
        ],
      ),
    );
    final people = [
      for (final talk in crew.chats)
        if (talk.only == null || agentOf(talk.only!) == null) talk,
    ];
    return RetroDesktopWindowScope(
      active: false,
      compact: false,
      child: RetroDesktopWindow(
        title: Text(w.workspace, maxLines: 1),
        padding: const EdgeInsets.fromLTRB(6, 2, 6, 6),
        // As high as what is in it, which a well would not be.
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.colors.paper,
            border: Border.all(color: t.colors.outline),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(1, 5, 1, 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final place in const [
                  Place.today,
                  Place.tasks,
                  Place.time,
                ])
                  _SideRow(
                    w.nameOf(place),
                    lead: host.kit.sign(signOfPlace(place), size: 18),
                    selected: c.place == place,
                    count: place == Place.today ? needs : 0,
                    counted: w.questionCount(needs),
                    onPressed: () => host.go(place),
                  ),
                heading(w.projects, w.newProject, host.newProject),
                for (final project in c.projects)
                  _SideRow(
                    c.projectName(project.id),
                    lead: _FolderMark(project.id, size: 24),
                    selected:
                        c.place == Place.projects &&
                        c.openedProject == project.id,
                    count: crew.roomOf(project.id).unread,
                    counted: w.unreadCount(crew.roomOf(project.id).unread),
                    onPressed: () => host.openRoom(project.id),
                  ),
                _SideRow(
                  w.allProjects,
                  lead: host.kit.sign(StudioSign.projects, size: 18),
                  selected:
                      c.place == Place.projects && c.openedProject == null,
                  onPressed: () => host.go(Place.projects),
                ),
                heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                RetroDesktopAnimatedRows<Talk>(
                  items: people,
                  keyOf: (talk) => talk.id,
                  itemBuilder: (context, talk) => _SideRow(
                    crew.titleOf(talk),
                    lead: TalkFace(talk, size: 24),
                    selected: c.place == Place.chats && c.openedChat == talk.id,
                    count: talk.unread,
                    counted: w.unreadCount(talk.unread),
                    onPressed: () => host.openTalk(talk.id),
                  ),
                ),
                if (c.place == Place.chats &&
                    (c.openedChat == null || c.openedChat == 'new'))
                  _SideRow(
                    w.newChat,
                    lead: host.kit.sign(StudioSign.write, size: 18),
                    selected: true,
                    onPressed: host.newChat,
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: _Rule(),
                ),
                _SideRow(
                  c.personName('maya'),
                  spoken:
                      '${w.settings}${w.listSeparator}${c.personName('maya')}',
                  lead: const _Face('maya', size: 24),
                  end: host.kit.sign(StudioSign.settings, size: 16),
                  selected: c.place == Place.settings,
                  onPressed: () => host.go(Place.settings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A line of the list: a sign or a face, a name, and how much is new.
class _SideRow extends StatelessWidget {
  const _SideRow(
    this.name, {
    required this.lead,
    required this.onPressed,
    this.selected = false,
    this.count = 0,
    this.counted,
    this.spoken,
    this.end,
  });

  static const inset = 10.0;

  final String name;
  final Widget lead;
  final bool selected;
  final int count;

  /// [count] in words, and the whole line where it says more than its name.
  final String? counted, spoken;
  final Widget? end;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => StintOpenRow(
    open: selected,
    child: RetroDesktopPressable(
      label: [
        spoken ?? name,
        if (count > 0) ?counted,
      ].join(context.words.listSeparator),
      selected: selected ? true : null,
      inside: true,
      onPressed: onPressed,
      child: ExcludeSemantics(
        child: _Line(
          lit: selected,
          height: 32,
          leading: SizedBox(width: 24, child: Center(child: lead)),
          trailing: count > 0 ? _Count(count) : end,
          child: Builder(
            builder: (context) => Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.desk.textTheme.row,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A line on paper, on the highlight while it is [lit].
class _Line extends StatelessWidget {
  const _Line({
    required this.lit,
    this.leading,
    this.trailing,
    this.height = 36,
    required this.child,
  });

  final bool lit;
  final double height;
  final Widget? leading, trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final line = Container(
      constraints: BoxConstraints(minHeight: height),
      color: lit ? context.desk.colors.highlight : null,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      alignment: AlignmentDirectional.centerStart,
      child: Builder(
        builder: (context) => IconTheme.merge(
          data: IconThemeData(color: context.desk.colors.text),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: context.desk.colors.text),
            child: Row(
              spacing: 9,
              children: [
                ?leading,
                Expanded(child: child),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
    return lit ? RetroDesktopOnHighlight(child: line) : line;
  }
}
