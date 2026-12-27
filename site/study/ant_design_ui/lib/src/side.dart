part of '../stint_ant_design.dart';

/// Where a row of the side leads: a place, a project's room or a chat.
typedef _Way = (Place place, String? id);

/// Everything there is to open, in the dark menu down the side: the places, the
/// projects and the chats, each with what is new in it. Drawn in, the places
/// alone.
class _Side extends StatelessWidget {
  const _Side({required this.narrow});

  /// Whether it shows its icons only.
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    final host = context.workspace;

    Widget news(int count, String said) =>
        AntBadge(count: count, size: AntSize.small, semanticLabel: said);
    AntMenuItem<_Way> place(Place place, {String? label}) => AntMenuItem(
      value: (place, null),
      label: label ?? w.nameOf(place),
      icon: kit.sign(signOfPlace(place)),
      extra: host.waitingIn(place) == 0
          ? null
          : news(host.waitingIn(place), host.waitingWords(place)),
    );
    AntMenuItem<_Way> chat(Talk talk) {
      final agent = switch (talk.only) {
        final who? => agentOf(who),
        null => null,
      };
      final state = agent == null ? null : crew.stateOf(agent.id);
      final marked = switch (state) {
        RawWorkState.working ||
        RawWorkState.needsYou ||
        RawWorkState.paused => true,
        _ => false,
      };
      return AntMenuItem(
        value: (Place.chats, talk.id),
        label: agent?.name ?? crew.titleOf(talk),
        icon: kit.sign(StudioSign.chats),
        extra: talk.unread == 0 && !marked
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  if (talk.unread > 0)
                    news(talk.unread, w.unreadCount(talk.unread)),
                  if (marked)
                    AntWorkMark(
                      state: state!,
                      semanticLabel: w.agentState(state),
                    ),
                ],
              ),
      );
    }

    final _Way open = switch (c.place) {
      Place.projects when !narrow => (Place.projects, c.openedProject),
      Place.chats when !narrow => (Place.chats, c.openedChat ?? 'new'),
      final place => (place, null),
    };
    return AntSider(
      collapsed: narrow,
      width: 232 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
      header: SafeArea(bottom: false, child: _Name(narrow: narrow)),
      child: AntMenu<_Way>(
        dark: true,
        collapsed: narrow,
        semanticLabel: w.goTo,
        value: open,
        onChanged: (way) => switch (way) {
          (Place.projects, final id?) => host.openRoom(id),
          (Place.chats, 'new') => host.newChat(),
          (Place.chats, final id?) => host.openTalk(id),
          (final place, _) => host.go(place),
        },
        items: narrow
            ? [for (final one in Place.tabs) place(one)]
            : [
                place(Place.today),
                place(Place.tasks),
                place(Place.time),
                AntMenuItem.group(
                  label: w.projects,
                  children: [
                    for (final project in c.projects)
                      AntMenuItem(
                        value: (Place.projects, project.id),
                        label: c.projectName(project.id),
                        icon: AntIcon(_projectIcon(context, project.id)),
                        extra: switch (crew.roomOf(project.id).unread) {
                          0 => null,
                          final unread => news(unread, w.unreadCount(unread)),
                        },
                      ),
                    AntMenuItem(
                      value: (Place.projects, null),
                      label: w.allProjects,
                      icon: kit.sign(StudioSign.projects),
                    ),
                  ],
                ),
                AntMenuItem.group(
                  label: w.nameOf(Place.chats),
                  children: [
                    for (final talk in crew.chats) chat(talk),
                    if (c.place == Place.chats &&
                        (c.openedChat == null || c.openedChat == 'new'))
                      AntMenuItem(
                        value: (Place.chats, 'new'),
                        label: w.newChat,
                        icon: kit.sign(StudioSign.write),
                      ),
                  ],
                ),
              ],
      ),
    );
  }
}

/// The app's sign and name over the menu.
class _Name extends StatelessWidget {
  const _Name({required this.narrow});

  final bool narrow;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    return SizedBox(
      height: 64,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: narrow ? 0 : 28),
        child: Row(
          mainAxisAlignment: narrow
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          spacing: 12,
          children: [
            const AntIcon(AntIcons.blockOutlined, size: 22, color: white),
            if (!narrow)
              Expanded(
                child: Text(
                  'Stint',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: context.type.base.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
