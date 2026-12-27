import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import 'kit.dart';
import 'new_project.dart';
import 'rooms.dart';

/// The studio for everything under it. It stands above the app's navigator, so
/// a menu, a sheet and a dialog read it too.
class StudioScope extends InheritedNotifier<StintCrew> {
  const StudioScope({
    super.key,
    required StintCrew crew,
    required this.host,
    required super.child,
  }) : super(notifier: crew);

  /// The state of the look's workspace.
  final GlobalKey<StudioHost> host;
}

extension StudioContext on BuildContext {
  /// The crew: who reads it is built again when it changes.
  StintCrew get crew =>
      dependOnInheritedWidgetOfExactType<StudioScope>()!.notifier!;

  /// The app round the page, for what a press does.
  StudioHost get host =>
      getInheritedWidgetOfExactType<StudioScope>()!.host.currentState!;

  StintWords get words => crew.c.words;
  StudioKit get kit => host.kit;
  bool get isPhone => MediaQuery.sizeOf(this).width < 600;
}

/// What the pages ask of the app round them: the ways from one to another, and
/// what several of them do. A look's workspace is one.
mixin StudioHost<T extends StatefulWidget> on State<T> {
  StintController get c;
  StudioKit get kit;
  StintWords get w => c.words;
  StintCrew get crew => c.crew;

  /// Whether the list of rooms and chats stands beside every page.
  bool get beside;

  /// Search, for a page that has none beside it.
  Widget? get searchAct;

  /// Adds an entry to the time sheet.
  Future<void> addTime();

  /// The look's own lines among those of Display in Settings.
  List<Widget> get ownDisplay => const [];

  final taskNavigator = GlobalKey<NavigatorState>();
  final roomNavigator = GlobalKey<NavigatorState>();
  final chatNavigator = GlobalKey<NavigatorState>();

  /// Board and List are two pages with one control over them: under this key it
  /// goes from one to the other, so its mark moves rather than starts anew.
  final taskViews = GlobalKey();

  /// The words Tasks is searched for.
  final search = TextEditingController();

  /// The stage Tasks shows on a phone.
  Stage stage = Stage.todo;

  /// How much in [place] waits for Maya herself: the questions on Today, and
  /// what people wrote to her. An agent's news stands in its row.
  int waitingIn(Place place) => switch (place) {
    Place.today => crew.needs.length,
    Place.chats => crew.chats.fold(
      0,
      (sum, talk) => switch (talk.last?.who) {
        final who? when agentOf(who) == null => sum + talk.unread,
        _ => sum,
      },
    ),
    _ => 0,
  };

  /// The view each project's room was left in: a task opened from it leads back
  /// there.
  final roomViews = <String, RoomView>{};

  /// The agent whose page opens with what it may do, rather than the talk.
  String? about;

  /// What Settings tells Maya of, by its line.
  final told = {0, 1, 2};
  void tell(int notice, {required bool on}) =>
      setState(() => on ? told.add(notice) : told.remove(notice));

  /// The project whose room the open task was opened from: closed, it leads back
  /// there.
  String? cameFrom;

  /// Whether a question of the app's own is open.
  bool asking = false;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  /// Whether the open task may be left. One that is there already keeps its
  /// changes by itself, and what can't be kept, an empty title, goes back to
  /// what it was; a new one asks.
  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (!c.draft!.isNew) {
      if (c.draft!.errors(w).isEmpty) c.saveTask();
      return true;
    }
    if (asking) return false;
    asking = true;
    try {
      final keep = await kit.ask<bool>(
        context,
        title: w.dirty,
        message: w.leaveMessage,
        answers: [
          (true, w.save, StudioAct.main),
          (false, w.discard, StudioAct.danger),
          (null, w.cancel, StudioAct.plain),
        ],
      );
      return mounted && keep != null && (!keep || c.saveTask());
    } finally {
      asking = false;
    }
  }

  Future<void> go(Place place) async {
    if (!await mayLeave() || !mounted) return;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(place);
  }

  Future<void> open(Task task, {String? from}) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      cameFrom = from;
      c.openTask(task);
    }
  }

  /// Leaves the open task for the page it was opened from.
  void leaveTask() {
    final from = cameFrom;
    cameFrom = null;
    from == null ? c.openTask(null) : c.showProject(from);
  }

  /// Opens a new task, once the open one may be left.
  Future<void> create({String? project}) async {
    if (!await mayLeave() || !mounted) return;
    cameFrom = project;
    c.newTask(project: project);
  }

  /// Opens a project's room.
  Future<void> openRoom(String project) async {
    if (await mayLeave() && mounted) c.showProject(project);
  }

  Future<void> openTalk(String id) async {
    if (!await mayLeave() || !mounted) return;
    c.navigate(Place.chats);
    c.openChat(id);
  }

  /// Starts a chat: whom it is for comes first.
  Future<void> newChat() async {
    await go(Place.chats);
    if (mounted && c.place == Place.chats) c.openChat('new');
  }

  /// Opens the chat with [who], or a new one.
  Future<void> message(String who) async {
    if (!await mayLeave() || !mounted) return;
    c.navigate(Place.chats);
    crew.chatWith([who]);
  }

  /// Opens the page about an agent: its rules, its routines and its week.
  Future<void> showAgent(String agent) async {
    if (!await mayLeave() || !mounted) return;
    about = agent;
    c.navigate(Place.chats);
    crew.chatWith([agent]);
  }

  /// Takes a chat out of the list, with a notice that puts it back.
  void deleteChat(Talk talk) {
    final title = crew.titleOf(talk), at = crew.removeChat(talk);
    kit.notice(
      context,
      w.chatDeleted(title),
      act: (w.undo, () => crew.restoreChat(talk, at)),
    );
  }

  Future<void> newProject() async {
    final id = await kit.sheet<String>(
      context,
      title: w.newProject,
      builder: (_) => [ProjectForm(crew)],
    );
    if (mounted && id != null) {
      kit.notice(context, w.projectReady(c.projectName(id)));
    }
  }

  /// Changes a project's dates, budget, people and brief.
  Future<void> editProject(String project) async {
    final plan = c.planOf(project), members = crew.roomOf(project).members;
    final saved = await kit.sheet<String>(
      context,
      title: c.projectName(project),
      builder: (_) => [ProjectForm(crew, project: project)],
    );
    if (!mounted || saved == null) return;
    kit.notice(
      context,
      w.saved,
      act: (
        w.undo,
        () {
          crew.roomOf(project).members = members;
          c.setPlan(plan);
        },
      ),
    );
  }

  /// What can be begun: a chat, a project, a task or an entry.
  List<
    ({StudioSign sign, String short, String name, Future<void> Function() act})
  >
  get beginnings => [
    (sign: StudioSign.chat, short: w.aChat, name: w.newChat, act: newChat),
    (
      sign: StudioSign.project,
      short: w.aProject,
      name: w.newProject,
      act: newProject,
    ),
    (sign: StudioSign.task, short: w.aTask, name: w.newTask, act: create),
    (sign: StudioSign.entry, short: w.anEntry, name: w.addEntry, act: addTime),
  ];

  /// The way to begin one of them, from [anchor].
  Future<void> startNew(BuildContext anchor) async {
    final all = beginnings;
    final chosen = await kit.menu<int>(
      anchor,
      label: w.startNew,
      choices: [
        for (final (i, one) in all.indexed)
          StudioChoice(i, one.short, leading: kit.sign(one.sign)),
      ],
    );
    if (mounted && chosen != null) await all[chosen].act();
  }

  /// Moves [task] to [stage], with a notice that takes it back.
  void moveTo(Task task, Stage stage) {
    final was = crew.stageOf(task);
    if (was == stage) return;
    crew.move(task, stage, 0, shown: crew.inStage(stage));
    kit.notice(
      context,
      w.movedTo(w.text(task.title), stage),
      act: (
        w.undo,
        () => crew.move(
          c.data.tasks.firstWhere((t) => t.id == task.id),
          was,
          0,
          shown: crew.inStage(was),
        ),
      ),
    );
  }

  void resetFilters() {
    search.clear();
    c.filter((f) => f.clear());
  }

  void save() {
    if (c.signedIn && c.draft?.dirty == true && c.saveTask()) {
      releaseSaveFocus();
      kit.notice(context, w.saved);
    }
  }

  Future<void> signOut() async {
    final sure = await kit.ask<bool>(
      context,
      title: w.signOutMessage,
      answers: [
        (true, w.signOut, StudioAct.danger),
        (null, w.cancel, StudioAct.plain),
      ],
    );
    if (mounted && sure == true) c.signIn(false);
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }
}
