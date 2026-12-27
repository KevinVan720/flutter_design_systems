import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import 'kit.dart';
import 'studio.dart';

/// The form of an entry in the time sheet: the day, from when to when, for which
/// project, and what was done. It comes back with whether it was added.
class EntryForm extends StatefulWidget {
  const EntryForm(this.c, {super.key});

  final StintController c;

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  late final draft = EntryDraft(
    widget.c.week == mondayOf(studyToday) ? studyToday : widget.c.week,
  );

  @override
  void dispose() {
    draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final kit = context.kit, c = widget.c, w = c.words;
      final errors = draft.submitted
          ? draft.errors(w)
          : const <String, String>{};
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: kit.between(14),
        children: [
          kit.date(
            context,
            label: w.date,
            value: draft.date,
            onChanged: (day) => draft.setStart(atMinute(day, draft.start)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              kit.fields(context, [
                kit.time(
                  context,
                  label: w.starts,
                  minute: draft.start,
                  onChanged: (minute) =>
                      draft.setStart(atMinute(draft.date, minute)),
                ),
                kit.time(
                  context,
                  label: w.ends,
                  minute: draft.end,
                  onChanged: (minute) => draft.update(() => draft.end = minute),
                ),
              ]),
              if (errors['start'] ?? errors['end'] case final error?)
                Semantics(
                  liveRegion: true,
                  child: KitText(
                    error,
                    style: kit
                        .text(context)
                        .quiet
                        .copyWith(color: kit.text(context).bad),
                  ),
                ),
            ],
          ),
          kit.choose<String>(
            context,
            label: w.project,
            value: draft.project,
            error: errors['project'],
            options: [for (final p in c.projects) (p.id, c.projectName(p.id))],
            onChanged: (id) => draft.update(() => draft.project = id),
          ),
          kit.write(
            context,
            label: w.note,
            hint: w.noteHint,
            error: errors['note'],
            lines: 2,
            most: 5,
            onChanged: (note) => draft.update(() => draft.note = note),
          ),
          kit.ways(
            context,
            other: (w.cancel, () => Navigator.pop(context)),
            main: (
              w.addEntry,
              () {
                if (c.addEntry(draft)) Navigator.pop(context, true);
              },
            ),
          ),
        ],
      );
    },
  );
}
