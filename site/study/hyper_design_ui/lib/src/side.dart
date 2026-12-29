part of '../stint_hyper_design.dart';

extension _Side on _WorkspaceState {
  /// What stands under the places at a wide window's side: the projects and the
  /// chats.
  List<Widget> _side() => [
    HyperSectionHeader(title: Text(w.projects)),
    for (final project in c.projects)
      HyperSideItem(
        icon: _ProjectTile(project.id, size: 24),
        label: c.projectName(project.id),
        badge: _new(crew.roomOf(project.id).unread),
        selected: c.place == Place.projects && c.openedProject == project.id,
        onPressed: () => openRoom(project.id),
      ),
    HyperSectionHeader(title: Text(w.nameOf(Place.chats))),
    for (final talk in crew.chats)
      StintOpenRow(
        key: ValueKey(talk.id),
        open: c.place == Place.chats && c.openedChat == talk.id,
        child: HyperSideItem(
          icon: TalkFace(talk, size: 24),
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
