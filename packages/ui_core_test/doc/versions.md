# What a new version may change

Version 2.2.2 takes ui_core `>=2.0.0 <4.0.0` and requires Flutter 3.47 or later (Dart 3.13), no newer
Flutter than the ui_core it takes.

ui_core_test follows semantic versioning, and for a checks package what a check counts as a fault is part of its API: a
design whose tests pass on one version passes on every later version on the same line. pub's caret reads a line as a
major from 1.0.0 on (^1.2.0 takes 1.x), and as a minor before it (^0.7.0 takes 0.7.x only), so before 1.0.0 a breaking
change takes a new minor and every other change a patch.

- **Breaking** (a new major; before 1.0.0, a new minor):
  - a check that fails a design it passed before: a new rule on by default, a stricter threshold, a kind of control it
    did not read before, an advisory that becomes a fault;
  - a check, a member or a parameter removed or renamed, or a parameter's default changed;
  - a change to the shape of `DesignReport` or to what `verify` throws on;
  - a ui_core constraint that leaves out a ui_core line it took.
- **Minor** (before 1.0.0, a patch):
  - a new check, guideline or parameter;
  - a new or stricter rule behind an opt-in that is off by default, or reported in `advisories`, which `verify` does not
    fail. The rule becomes the default only in the next major, and the CHANGELOG says so when it lands.
- **Patch**: a check that stops failing a design it failed wrongly (a false fault), clearer messages, docs.

A report's lines are written for people: their wording may change in a minor or a patch, so a test that matches a
problem's exact words may need its words updated. What `verify` passes and fails does not change within a line.

From 1.0.0 on, a ui_core minor needs no ui_core_test release: the caret takes it.

See the CHANGELOG for changes to measurements and migration instructions: its "Moving from 1.x" lists every change
2.0.0 makes, and `dart fix --apply` makes the renames of 2.0.0 and 2.2.0.

## Names

Every check is named `Design…Check`, and the report it returns is a `DesignReport`. A check is named for what it reads
in a design, not for a widget. 2.2.0 renamed `look` to `label`, `isAligned` to `isClean` and `DesignPalette.briefs` to
`DesignPalette.common`; the former names work until 3.0.0, and `dart fix --apply` makes the change.
