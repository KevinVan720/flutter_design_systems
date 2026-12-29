/// Terminal-style Flutter controls on a monospace character grid.
///
/// Load the bundled fonts with [termLoadFonts] and run your application in
/// [TermApp], or mount [TermHost] in another app's `builder`. The painters
/// and surfaces the parts are drawn with, for a part of your own, are in
/// `terminal_parts.dart`.
/// [TermThemeData.fromPalette] builds the theme from a palette of your own. [TermPane], [TermButton] and [TermScaffold]
/// share box-drawn frames, inverse selection and keyboard navigation.
library;

// ui_core's types a page gives the parts, so that it needs no other import.
export 'package:ui_core/ui_core.dart'
    show
        RawCommand,
        RawCommandShortcut,
        RawMenuEntry,
        RawNamedPalette,
        RawRadioGroupTraversal,
        RawRangeValues,
        RawSplitAction,
        RawTextField,
        RawWidgetsLocalizations;

export 'terminal/box_set.dart';
export 'terminal/brackets.dart';
export 'terminal/component_themes.dart';
export 'terminal/crt.dart';
export 'terminal/glyphs.dart';
export 'terminal/cursor.dart';
export 'terminal/components/actions.dart';
export 'terminal/components/animated_rows.dart';
export 'terminal/components/arriving_text.dart';
export 'terminal/components/board.dart';
export 'terminal/components/button.dart';
export 'terminal/components/charts.dart';
export 'terminal/components/data_views.dart';
export 'terminal/components/stat_message.dart';
export 'terminal/components/chips.dart';
export 'terminal/components/code_block.dart';
export 'terminal/components/command_palette.dart' hide termMatchRanges;
export 'terminal/components/confirm.dart';
export 'terminal/components/containers.dart'
    hide termAvatarGroupWidth, termRowShade;
export 'terminal/components/counter.dart';
export 'terminal/components/dialog.dart';
export 'terminal/components/editing.dart';
export 'terminal/components/feedback.dart';
export 'terminal/components/fieldset.dart';
export 'terminal/components/follow_end.dart';
export 'terminal/components/host.dart';
export 'terminal/components/image_viewer.dart';
export 'terminal/components/inputs.dart';
export 'terminal/components/key_hint.dart' hide termKeyLabel, termKeysShown;
export 'terminal/components/list_tile.dart';
export 'terminal/components/mentions.dart';
export 'terminal/components/navigation.dart';
export 'terminal/components/notice.dart';
export 'terminal/components/overlays.dart';
export 'terminal/components/page_ground.dart';
export 'terminal/components/pane.dart';
export 'terminal/components/pickers.dart';
export 'terminal/components/range.dart';
export 'terminal/components/route.dart';
export 'terminal/components/select.dart';
export 'terminal/components/selection.dart';
export 'terminal/components/sound_bars.dart';
export 'terminal/components/status.dart';
export 'terminal/components/swap.dart';
export 'terminal/components/text_field.dart';
export 'terminal/components/wayfinding.dart';
export 'terminal/components/work_mark.dart';
export 'terminal/fonts.dart';
export 'terminal/grid.dart';
export 'terminal/localizations.dart';
export 'terminal/page_pattern.dart';
export 'terminal/palette.dart';
export 'terminal/progress_glyphs.dart';
export 'terminal/style.dart';
export 'terminal/theme.dart';
export 'terminal/tour.dart';
