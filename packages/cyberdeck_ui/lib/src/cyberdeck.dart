/// Cyberdeck: flat, boxy parts whose corners are cut at 45 degrees, three
/// text colours with fixed jobs, and the keyboard's focus as corner pips.
///
/// The surfaces, painters and helpers the parts are drawn with, for a part of
/// your own, are in `cyberdeck_parts.dart`.
library;

// ui_core's types a page gives the parts, so that it needs no other import.
export 'package:ui_core/ui_core.dart'
    show
        RawCarouselController,
        RawCommand,
        RawCorner,
        RawCornerStyle,
        RawCorners,
        RawDataColumn,
        RawDataTableController,
        RawForm,
        RawGlyph,
        RawGlyphs,
        RawMotion,
        RawNamedPalette,
        RawPieSlice,
        RawRangeValues,
        RawSplitAction,
        RawStyle,
        RawSwipeAction,
        RawTapTargetScope,
        RawTextField,
        RawThemeExtension,
        RawThemeExtensions,
        RawTimeOfDay,
        RawTreeController,
        RawTypeface;

export 'cyberdeck/actions.dart';
export 'cyberdeck/animated_rows.dart';
export 'cyberdeck/app.dart';
export 'cyberdeck/arriving_text.dart';
export 'cyberdeck/board.dart';
export 'cyberdeck/button.dart';
export 'cyberdeck/charts.dart';
export 'cyberdeck/chat.dart';
export 'cyberdeck/choices.dart'
    hide
        CyberdeckCheckIndicator,
        CyberdeckRadioIndicator,
        CyberdeckSwitchIndicator;
export 'cyberdeck/code_block.dart';
export 'cyberdeck/confirm.dart';
export 'cyberdeck/containers.dart';
export 'cyberdeck/counter.dart';
export 'cyberdeck/date_time_picker.dart';
export 'cyberdeck/dial_picker.dart';
export 'cyberdeck/cut.dart' show CyberdeckCutBorder, CyberdeckDiamondBorder;
export 'cyberdeck/feedback.dart';
export 'cyberdeck/follow_end.dart';
export 'cyberdeck/fonts.dart' hide cyberdeckRegisteredFamily;
export 'cyberdeck/gauge.dart';
export 'cyberdeck/heatmap.dart';
export 'cyberdeck/image_viewer.dart';
export 'cyberdeck/inputs.dart';
export 'cyberdeck/lists.dart';
export 'cyberdeck/mentions.dart';
export 'cyberdeck/navigation.dart' hide CyberdeckTabSurface;
export 'cyberdeck/overlays.dart'
    hide
        cyberdeckMenuEntryRow,
        cyberdeckMenuRowColors,
        cyberdeckMenuSide,
        cyberdeckRaise;
export 'cyberdeck/page_transitions.dart';
export 'cyberdeck/pickers.dart';
export 'cyberdeck/ruler_picker.dart';
export 'cyberdeck/scatter.dart';
export 'cyberdeck/stat.dart';
export 'cyberdeck/sliders.dart';
export 'cyberdeck/sound_bars.dart';
export 'cyberdeck/swap.dart';
export 'cyberdeck/text_field.dart';
export 'cyberdeck/text_selection.dart';
export 'cyberdeck/theme.dart';
export 'cyberdeck/wayfinding.dart';
export 'cyberdeck/work_mark.dart';
