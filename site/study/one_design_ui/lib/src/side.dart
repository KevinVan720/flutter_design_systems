part of '../stint_one_design.dart';

extension _Side on _WorkspaceState {
  /// What stands under the places at a wide window's side: what runs, the
  /// projects and the chats.
  List<Widget> _side() => [
    if (c.place != Place.today) const _NowBar(),
    _SideName(w.projects),
    for (final project in c.projects)
      OneSideItem(
        icon: _ProjectTile(project.id, size: 22),
        label: c.projectName(project.id),
        badge: _new(crew.roomOf(project.id).unread),
        selected: c.place == Place.projects && c.openedProject == project.id,
        onPressed: () => openRoom(project.id),
      ),
    _SideName(w.nameOf(Place.chats)),
    for (final talk in crew.chats)
      StintOpenRow(
        key: ValueKey(talk.id),
        open: c.place == Place.chats && c.openedChat == talk.id,
        child: OneSideItem(
          icon: TalkFace(talk, size: 22),
          label: switch (talk.only) {
            final who? => crew.shortName(who),
            null => crew.titleOf(talk),
          },
          badge: _new(talk.unread),
          selected: c.place == Place.chats && c.openedChat == talk.id,
          onPressed: () => openTalk(talk.id),
        ),
      ),
  ];

  String? _new(int count) => count == 0 ? null : w.number(count);
}

/// The name over a part of the list at the side; without the names a dotted
/// line.
class _SideName extends StatelessWidget {
  const _SideName(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < 160
        ? const Padding(
            padding: EdgeInsets.fromLTRB(6, 6, 6, 18),
            child: OneDivider.dotted(),
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Semantics(
              header: true,
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.look.textTheme.heading,
              ),
            ),
          ),
  );
}

/// The timer that runs, as Samsung's Now bar shows it: a dark pill that leads
/// back to Today.
class _NowBar extends StatelessWidget {
  const _NowBar();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final timer = c.data.timer, task = host.timer.task;
    if (timer == null || task == null) return const SizedBox.shrink();
    final type = context.look.textTheme, colors = context.colors;
    final dark = colors.brightness == Brightness.dark;
    final fill = dark ? colors.menu : const Color(0xFF1B1B1E);
    const ink = Color(0xFFFFFFFF);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: RawButton(
        onPressed: () => host.showTimer(),
        semanticLabel: [
          w.runningTimer,
          w.text(task.title),
        ].join(w.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) => OneSurface(
          states: states,
          face: OneFace(
            fill: fill,
            radius: 100,
            line: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          child: LayoutBuilder(
            builder: (context, box) => Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                spacing: 12,
                children: [
                  const OneTile(icon: OneIcon(OneIcons.timer), size: 36),
                  if (box.maxWidth >= 160)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Ticks(
                            builder: (now) => Text(
                              w.elapsed(now.difference(timer.start)),
                              textDirection: TextDirection.ltr,
                              style: type.label.copyWith(
                                color: ink,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                          Text(
                            w.text(task.title),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.secondary.copyWith(
                              color: ink.withValues(alpha: .72),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (box.maxWidth >= 160) const SizedBox(width: 6),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
