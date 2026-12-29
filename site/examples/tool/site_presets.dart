// What each preset changes, read from its theme beside its look's own when the
// site is built, so that a preset's page can't drift from its code.
// site/tool/build.sh runs it before generating the pages:
//
//   flutter test tool/site_presets.dart --dart-define=out=<file>
//
// A theme tells its settings by name (Diagnosticable). [_facts] picks those
// worth telling a reader and says them in a word or two; a page shows the first
// six that differ. It fails when a setting of the list is in no preset's
// changes, as after a rename.
import 'dart:convert';
import 'dart:io';

import 'package:ant_design_ui/ant_design_ui.dart' show AntThemeData;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart'
    show GlossGlaze, GlossPageTexture, GlossThemeData;
import 'package:hologram_ui/hologram_ui.dart' show HologramThemeData;
import 'package:lacquer_ui/lacquer_ui.dart' show LacquerThemeData;
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    show GlassStyle;
import 'package:minimal_ui/minimal_ui.dart'
    show
        MinimalCardTreatment,
        MinimalComponentThemes,
        MinimalStyle,
        MinimalThemeData;
import 'package:nothing_ui/nothing_ui.dart' show NothingThemeData;
import 'package:spectrum_ui/spectrum_ui.dart'
    show SpectrumButtonVariant, SpectrumThemeData;
import 'package:stint_ant_design/design/theme.dart' as ant;
import 'package:stint_appliance/design/theme.dart' as appliance;
import 'package:stint_brutal/design/theme.dart' as brutal;
import 'package:stint_carbon/design/theme.dart' as carbon;
import 'package:stint_civic/design/theme.dart' as civic;
import 'package:stint_clay/design/theme.dart' as clay;
import 'package:stint_comic/design/theme.dart' as comic;
import 'package:stint_cyberdeck/design/theme.dart' as cyberdeck;
import 'package:stint_fluent2_design/design/theme.dart' as fluent2;
import 'package:stint_frosted/design/theme.dart' as frosted;
import 'package:stint_gloss/design/theme.dart' as gloss;
import 'package:stint_hologram/design/theme.dart' as hologram;
import 'package:stint_hyper_design/design/theme.dart' as hyper;
import 'package:stint_keycap/design/theme.dart' as keycap;
import 'package:stint_lacquer/design/theme.dart' as lacquer;
import 'package:stint_ledger/design/theme.dart' as ledger;
import 'package:stint_liquid_glass_design/design/theme.dart' as liquid_glass;
import 'package:stint_material_expressive/design/theme.dart'
    as material_expressive;
import 'package:stint_minimal/design/theme.dart' as minimal;
import 'package:stint_neumorphism/design/theme.dart' as neumorphism;
import 'package:stint_northern_lights/design/theme.dart' as northern_lights;
import 'package:stint_nothing/design/theme.dart' as nothing;
import 'package:stint_one_design/design/theme.dart' as one_ui;
import 'package:stint_pixel_art/design/theme.dart' as pixel_art;
import 'package:stint_polariscope/design/theme.dart' as polariscope;
import 'package:stint_retro_desktop/design/theme.dart' as retro_desktop;
import 'package:stint_sketch/design/theme.dart' as sketch;
import 'package:stint_spectrum/design/theme.dart' as spectrum;
import 'package:stint_streamline/design/theme.dart' as streamline;
import 'package:stint_studio/design/theme.dart' as studio;
import 'package:stint_terminal/design/theme.dart' as terminal;

enum _As {
  word,
  px,
  percent,
  number,
  density,
  font,
  radius,
  colour,
  onOff,
  motion,
  pill,
  expressive,
}

/// A setting by its [path] in the theme, its [name] on the page, how its value
/// is said, its own [words] for some values, and what stands for none.
class _Fact {
  const _Fact(
    this.path,
    this.name, {
    this.as = _As.word,
    this.words = const {},
    this.or,
  });
  final String path;
  final String name;
  final _As as;
  final Map<String, String> words;
  final String? or;
}

const _facts = <String, List<_Fact>>{
  'ant': [
    _Fact('pen', 'Lines', as: _As.px),
    _Fact('shadow', 'Card shadow'),
    _Fact('desktop.corners.base', 'Corners', as: _As.px),
    _Fact('desktop.metrics.controlHeight', 'Button height', as: _As.px),
    _Fact(
      'desktop.textTheme.typeface.family',
      'Type',
      as: _As.font,
      or: 'the system’s',
    ),
    _Fact('desktop.colors.layout', 'Page', as: _As.colour),
  ],
  'appliance': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('density.vertical', 'Controls', as: _As.density),
    _Fact('texture.kind', 'Plastic'),
    _Fact('lamp.form', 'Lamps'),
    _Fact(
      'display',
      'Display',
      words: {'lcd': 'LCD', 'eInk': 'e-ink', 'vfd': 'fluorescent'},
    ),
    _Fact('knob.form', 'Knobs'),
    _Fact('moulding.travel', 'Key travel', as: _As.px),
  ],
  'brutal': [
    _Fact('shape', 'Corners', as: _As.radius, or: '0'),
    _Fact('borderWidth', 'Lines', as: _As.px),
    _Fact('shadow.offset', 'Shadow', as: _As.px),
    _Fact('shadow.fill', 'Shadow fill'),
    _Fact(
      'press',
      'Pressed',
      words: {'sink': 'sinks', 'lift': 'lifts', 'none': 'stays'},
    ),
    _Fact(
      'lettering',
      'Lettering',
      words: {'upper': 'capitals', 'asWritten': 'as written'},
    ),
    _Fact('controlHeight', 'Button height', as: _As.px),
  ],
  'carbon': [
    _Fact('colors.background', 'Page', as: _As.colour),
    _Fact('colors.layer01', 'Cards', as: _As.colour),
    _Fact('colors.textPrimary', 'Words', as: _As.colour),
    _Fact('colors.interactive', 'Accent', as: _As.colour),
  ],
  'civic': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('density.vertical', 'Controls', as: _As.density),
    _Fact('edge.depth', 'Button edge', as: _As.px),
    _Fact('typeface.family', 'Type', as: _As.font),
    _Fact('underline.thickness', 'Link underline', as: _As.px),
    _Fact('tabForm', 'Tabs'),
    _Fact('tagForm', 'Tags'),
    _Fact('noticeRule', 'Notice line', as: _As.px),
    _Fact('measure', 'Text width', as: _As.px),
  ],
  'clay': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('shapeScheme.depth', 'Relief', as: _As.percent),
    _Fact('relief.shadow', 'Shadow', as: _As.percent),
    _Fact('sheen.kind', 'Surface', words: {'gloss': 'glossy'}),
    _Fact(
      'press',
      'Pressed',
      words: {'sink': 'sinks', 'squash': 'squashes', 'none': 'stays'},
    ),
    _Fact(
      'light.direction',
      'Light from',
      words: {
        'AlignmentDirectional.topStart': 'the corner',
        'Alignment.topCenter': 'the top',
      },
    ),
    _Fact('density.vertical', 'Controls', as: _As.density),
  ],
  'comic': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('shapeScheme.stroke', 'Lines', as: _As.px),
    _Fact('pen.kind', 'Pen'),
    _Fact('screen.pitch', 'Dots apart', as: _As.px),
    _Fact('print.depth', 'Shadow', as: _As.percent, or: '1'),
    _Fact('typeface.display.family', 'Titles', as: _As.font),
    _Fact('focusForm', 'Focus'),
    _Fact('density.vertical', 'Controls', as: _As.density),
  ],
  'cyberdeck': [
    _Fact('shapeScheme.corners.medium', 'Corner cuts', as: _As.px),
    _Fact('effects.grid.kind', 'Grid'),
    _Fact('lineStyle', 'Lines'),
    _Fact('shapeScheme.stroke', 'Line weight', as: _As.px),
    _Fact(
      'selection',
      'Chosen',
      words: {
        'invert': 'filled',
        'underline': 'underlined',
        'bracket': 'in brackets',
      },
    ),
    _Fact('focusIndicator', 'Focus'),
    _Fact('effects.hazardStripes', 'Hazard stripes', as: _As.onOff),
    _Fact('density.vertical', 'Controls', as: _As.density),
  ],
  'fluent2': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('density.vertical', 'Controls', as: _As.density),
    _Fact('strokes.thin', 'Lines', as: _As.px),
    _Fact('iconFill', 'Filled icons', words: {'interactive': 'when chosen'}),
    _Fact('typeface.family', 'Type', as: _As.font),
    _Fact('motion.durations', 'Motion', as: _As.motion),
    _Fact(
      'flavor',
      'Follows',
      words: {'web': 'Fluent on the web', 'windows': 'Windows'},
    ),
  ],
  'frosted': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact(
      'thickness',
      'Glass',
      words: {'ultraThin': 'thinnest', 'ultraThick': 'thickest'},
    ),
    _Fact(
      'backdrop',
      'Behind it',
      words: {
        'FrostedBackdrop.dawn': 'light',
        'FrostedBackdrop.plain': 'one colour',
        'FrostedBackdrop.decoration': 'a picture',
      },
    ),
    _Fact('density.vertical', 'Controls', as: _As.density),
    _Fact('displayTypeface.family', 'Headings', as: _As.font),
    _Fact('typeface.family', 'Type', as: _As.font),
    _Fact('grain.amount', 'Grain', as: _As.percent),
    _Fact('rim.strength', 'Rim', as: _As.percent),
    _Fact(
      'opaqueMaterials',
      'Panes',
      words: {'false': 'clear', 'opaque materials': 'solid'},
    ),
  ],
  'gloss': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('controlHeight', 'Button height', as: _As.px),
    _Fact('glaze', 'Glaze'),
    _Fact('pageTexture', 'Page'),
    _Fact('wellDepth', 'Relief', as: _As.percent),
    _Fact(
      'weight',
      'Words',
      words: {
        'w500': 'medium',
        'w600': 'semibold',
        'w700': 'bold',
        'w800': 'heavy',
      },
    ),
    _Fact('family', 'Type', as: _As.font),
  ],
  'hologram': [
    _Fact('type', 'Type', as: _As.font),
    _Fact('effects.raster', 'Raster', as: _As.percent),
    _Fact('effects.bloom', 'Glow', as: _As.percent),
    _Fact('effects.depth', 'Depth', as: _As.percent),
    _Fact('effects.instability', 'Flicker', as: _As.percent),
    _Fact('effects.rise', 'Rise', as: _As.percent),
  ],
  'hyper': [
    _Fact('feel.corners', 'Corners', as: _As.percent),
    _Fact('density.vertical', 'Controls', as: _As.density),
    _Fact('bar', 'Bar'),
    _Fact('feel.glass.tint', 'Glass', words: {'1': 'clear', '100': 'solid'}),
    _Fact(
      'feel.give',
      'Pressed',
      words: {'both': 'gives way', 'none': 'stays'},
    ),
  ],
  'keycap': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact(
      'profile.dish',
      'Key tops',
      words: {'cylindrical': 'hollow', 'spherical': 'dished'},
    ),
    _Fact(
      'backlight.mode',
      'Light',
      words: {'accent': 'round the key', 'legends': 'through the letters'},
    ),
    _Fact(
      'legend',
      'Letters',
      words: {'centred': 'in the middle', 'topStart': 'in the corner'},
    ),
    _Fact('finish.grain', 'Grain', as: _As.percent),
    _Fact('finish.sheen', 'Sheen', as: _As.percent),
    _Fact('density.vertical', 'Controls', as: _As.density),
  ],
  'lacquer': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('headings', 'Headings', as: _As.font),
    _Fact('type', 'Type', as: _As.font),
    _Fact('metrics.controlHeight', 'Button height', as: _As.px),
    _Fact(
      'ornament.frame',
      'Frame',
      words: {
        'LacquerFrame.ribbed': 'ribbed',
        'LacquerFrame.meander': 'Greek key',
        'LacquerFrame.stepped': 'stepped',
        'LacquerFrame.plain': 'plain',
        'LacquerFrame.custom': 'three strips',
      },
    ),
    _Fact('shapeScheme.stroke', 'Lines', as: _As.px),
    _Fact('ornament.step', 'Corner cut'),
    _Fact('ornament.rule', 'Rules', words: {'speedLines': 'speed lines'}),
    _Fact('metrics.checkbox', 'Checkboxes', as: _As.px),
    _Fact('ornament.polish', 'Polish', as: _As.percent),
  ],
  'ledger': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('typeface.sans.family', 'Type', as: _As.font),
    _Fact('typeface.serif.family', 'Headings', as: _As.font),
    _Fact('marks.paper.grain', 'Paper'),
    _Fact('marks.slipEdge', 'Slip edge'),
    _Fact('marks.leader.style', 'Leaders'),
    _Fact('marks.stamp.shape', 'Stamp'),
    _Fact('density.vertical', 'Controls', as: _As.density),
  ],
  'liquid_glass': [
    _Fact('thickness', 'Bends the page', as: _As.percent),
    _Fact('frost', 'Blurs the page', as: _As.percent),
    _Fact('milk', 'Milkiness', as: _As.percent),
    _Fact('shadow', 'Shadow', as: _As.percent),
    _Fact('rim', 'Rim'),
    _Fact('touch', 'Under a finger'),
  ],
  'material_expressive': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('density.vertical', 'Controls', as: _As.density),
    _Fact('motion.scheme', 'Motion'),
    _Fact('type.display.family', 'Headings', as: _As.font),
    _Fact('type.text.family', 'Type', as: _As.font),
    _Fact('avatarTheme.shape', 'Avatars', as: _As.expressive, or: ''),
  ],
  'minimal': [
    _Fact('hairline', 'Lines', as: _As.px),
    _Fact('cards', 'Cards', words: {'inset': 'set in'}),
    _Fact('shapeScheme.corners.small', 'Corners', as: _As.px),
    _Fact('mainButton', 'Main button'),
    _Fact('deleteButton', 'Delete button'),
    _Fact('components.primaryButton.shape', 'Buttons', as: _As.pill, or: ''),
    _Fact('components.tag.shape', 'Labels', as: _As.pill, or: ''),
    _Fact('typeface.sans.family', 'Type', as: _As.font),
    _Fact('headings', 'Headings', as: _As.font),
    _Fact('density.vertical', 'Controls', as: _As.density, or: '0'),
    _Fact(
      'dividers.ruled',
      'Between rows',
      words: {'rules': 'a line', 'none': 'space'},
    ),
    _Fact('iconStroke', 'Icon lines', as: _As.px),
  ],
  'neumorphism': [
    _Fact('shapeScheme.corners.medium', 'Corners', as: _As.px),
    _Fact('density.vertical', 'Controls', as: _As.density, or: '0'),
    _Fact('shapeScheme.depth', 'Relief', as: _As.percent),
    _Fact('relief.form', 'Faces', or: 'as each part has it'),
    _Fact('relief.blur', 'Shadow blur', as: _As.percent),
    _Fact('relief.intensity', 'Shadow strength', as: _As.percent),
  ],
  'northern_lights': [
    _Fact('effects.light', 'Light', as: _As.percent),
    _Fact('effects.reach', 'Reach', as: _As.percent),
    _Fact('effects.rise', 'Height', as: _As.percent),
    _Fact('effects.curtain', 'Curtains', as: _As.percent),
    _Fact('effects.drift', 'Drift', as: _As.percent),
  ],
  'nothing': [
    _Fact('titles', 'Titles', words: {'dots': 'in dots'}),
    _Fact('figures', 'Figures', words: {'dots': 'in dots'}),
    _Fact(
      'corners.control',
      'Buttons',
      words: {'4': '4 px', 'Infinity': 'round'},
    ),
    _Fact('corners.card', 'Cards', as: _As.px),
    _Fact('corners.field', 'Fields', as: _As.px),
    _Fact('corners.dialog', 'Dialogs', as: _As.px),
  ],
  'one_ui': [
    _Fact('feel.corners', 'Corners', as: _As.percent, or: '1'),
    _Fact('feel.headroom', 'Room over a title', as: _As.percent, or: '1'),
    _Fact('bar', 'Bar'),
  ],
  'pixel_art': [
    _Fact('pixelSize', 'Pixel', as: _As.px),
    _Fact(
      'relief',
      'Relief',
      words: {
        'PixelEffects.full': 'bands and bevels',
        'PixelEffects.quiet': 'on keys only',
        'PixelEffects.plain': 'none',
      },
    ),
    _Fact('colors.background', 'Page', as: _As.colour),
    _Fact('colors.fill.face', 'Main colour', as: _As.colour),
  ],
  'polariscope': [
    _Fact('effects.bands.strength', 'Bands', as: _As.percent),
    _Fact('effects.bands.cover', 'Reach', as: _As.percent),
    _Fact('effects.orders', 'Orders of colour', as: _As.number),
    _Fact('effects.bands.drift', 'Drift', as: _As.percent),
    _Fact('colors.key', 'Main colour', as: _As.colour),
  ],
  'retro_desktop': [
    _Fact('titleBar.finish', 'Title bar'),
    _Fact('titleBar.centerTitle', 'Title', words: {'centred': 'in the middle'}),
    _Fact('titleBar.controls', 'Window buttons'),
    _Fact('bevel.hard', 'Bevel', words: {'false': 'soft'}),
    _Fact('bevel.depth', 'Bevel width', as: _As.px),
    _Fact('scrollArrows', 'Scroll arrows'),
    _Fact('strokes.heavy', 'Heavy lines', as: _As.px),
  ],
  'sketch': [
    _Fact('shapes.corners.medium', 'Corners', as: _As.px),
    _Fact('pen.weight', 'Line thickness', as: _As.percent),
    _Fact('effects.wobble', 'Line wobble', as: _As.percent),
    _Fact(
      'effects.hatch.pattern',
      'Fill',
      words: {
        'hachure': 'hatched',
        'solid': 'flat',
        'crossHatch': 'cross-hatched',
      },
    ),
    _Fact('paper.kind', 'Paper'),
    _Fact('metrics.buttonHeight', 'Button height', as: _As.px),
    _Fact('effects.overshoot', 'Lines past a corner', as: _As.percent),
  ],
  'spectrum': [
    _Fact('corners.control', 'Corners', as: _As.px),
    _Fact('corners.panel', 'Panels', as: _As.px),
    _Fact('otherButtons', 'Other buttons'),
    _Fact('colors.layer1', 'Frame', as: _As.colour),
    _Fact('colors.base', 'Page', as: _As.colour),
    _Fact('colors.accent', 'Accent', as: _As.colour),
  ],
  'streamline': [
    _Fact('effects.finish', 'Chrome'),
    _Fact('effects.reflection', 'Reflection', as: _As.percent),
    _Fact('effects.lampGlow', 'Lamp', as: _As.percent),
    _Fact('effects.ornament', 'Ornament', as: _As.onOff),
    _Fact('colors.accent', 'Main colour', as: _As.colour),
  ],
  'studio': [
    _Fact(
      'panel.grain',
      'Panel',
      words: {'none': 'smooth', 'stipple': 'stippled'},
    ),
    _Fact('legend', 'Legends'),
    _Fact('lamp.shape', 'Lamps'),
    _Fact('knob.pointer', 'Knob mark'),
    _Fact(
      'knob.bar',
      'Knobs',
      words: {'false': 'round', 'chicken-head bar': 'chicken-head'},
    ),
    _Fact(
      'display.figures',
      'Figures',
      words: {'face': 'typeset', 'segments': 'in segments'},
    ),
    _Fact('key.travel', 'Key travel', as: _As.percent),
    _Fact('density.vertical', 'Controls', as: _As.density),
  ],
  'terminal': [
    _Fact('box.line', 'Frames', words: {'doubled': 'double'}),
    _Fact('box.weight', 'Frame weight', as: _As.px),
    _Fact('box.corners', 'Corners'),
    _Fact('cursor.shape', 'Cursor'),
    _Fact('grid.fontSize', 'Letters', as: _As.px),
    _Fact('grid.lineHeight', 'Line height', as: _As.px),
    _Fact('crt.glow', 'Glow', as: _As.percent),
    _Fact('box.glyphs.corner', 'Drawn with', or: 'lines'),
  ],
};

typedef _Theme = Object Function(String? style, Brightness brightness);

final _looks = <String, ({Map<String, String> styles, _Theme theme})>{
  'ant': (
    styles: ant.siteStyles,
    theme: (style, brightness) => ant.siteTheme(style, null, brightness),
  ),
  'appliance': (
    styles: appliance.siteStyles,
    theme: (style, brightness) => appliance.siteTheme(style, null, brightness),
  ),
  'brutal': (
    styles: brutal.siteStyles,
    theme: (style, brightness) => brutal.siteTheme(style, null, brightness),
  ),
  'carbon': (
    styles: carbon.siteStyles,
    theme: (style, brightness) => carbon.siteTheme(style, null, brightness),
  ),
  'pixel_art': (
    styles: pixel_art.siteStyles,
    theme: (style, brightness) => pixel_art.siteTheme(style, null, brightness),
  ),
  'northern_lights': (
    styles: northern_lights.siteStyles,
    theme: (style, brightness) =>
        northern_lights.siteTheme(style, null, brightness),
  ),
  'nothing': (
    styles: nothing.siteStyles,
    theme: (style, brightness) => nothing.siteTheme(style, null, brightness),
  ),
  'one_ui': (
    styles: one_ui.siteStyles,
    theme: (style, brightness) => one_ui.siteTheme(style, null, brightness),
  ),
  'polariscope': (
    styles: polariscope.siteStyles,
    theme: (style, brightness) =>
        polariscope.siteTheme(style, null, brightness),
  ),
  'civic': (
    styles: civic.siteStyles,
    theme: (style, brightness) => civic.siteTheme(style, null, brightness),
  ),
  'clay': (
    styles: clay.siteStyles,
    theme: (style, brightness) => clay.siteTheme(style, null, brightness),
  ),
  'comic': (
    styles: comic.siteStyles,
    theme: (style, brightness) => comic.siteTheme(style, null, brightness),
  ),
  'cyberdeck': (
    styles: cyberdeck.siteStyles,
    theme: (style, brightness) => cyberdeck.siteTheme(style, null, brightness),
  ),
  'fluent2': (
    styles: fluent2.siteStyles,
    theme: (style, brightness) => fluent2.siteTheme(style, null, brightness),
  ),
  'frosted': (
    styles: frosted.siteStyles,
    theme: (style, brightness) => frosted.siteTheme(style, null, brightness),
  ),
  'gloss': (
    styles: gloss.siteStyles,
    theme: (style, brightness) => gloss.siteTheme(style, null, brightness),
  ),
  'hyper': (
    styles: hyper.siteStyles,
    theme: (style, brightness) => hyper.siteTheme(style, null, brightness),
  ),
  'hologram': (
    styles: hologram.siteStyles,
    theme: (style, brightness) => hologram.siteTheme(style, null, brightness),
  ),
  'keycap': (
    styles: keycap.siteStyles,
    theme: (style, brightness) => keycap.siteTheme(style, null, brightness),
  ),
  'lacquer': (
    styles: lacquer.siteStyles,
    theme: (style, brightness) => lacquer.siteTheme(style, null, brightness),
  ),
  'ledger': (
    styles: ledger.siteStyles,
    theme: (style, brightness) => ledger.siteTheme(style, null, brightness),
  ),
  'liquid_glass': (
    styles: liquid_glass.siteStyles,
    theme: (style, _) => liquid_glass.siteGlassStyle(style),
  ),
  'material_expressive': (
    styles: material_expressive.siteStyles,
    theme: (style, brightness) =>
        material_expressive.siteTheme(style, null, brightness),
  ),
  'minimal': (
    styles: minimal.siteStyles,
    theme: (style, brightness) => minimal.siteTheme(style, null, brightness),
  ),
  'neumorphism': (
    styles: neumorphism.siteStyles,
    theme: (style, brightness) =>
        neumorphism.siteTheme(style, null, brightness),
  ),
  'retro_desktop': (
    styles: retro_desktop.siteStyles,
    theme: (style, brightness) =>
        retro_desktop.siteTheme(style, null, brightness),
  ),
  'sketch': (
    styles: sketch.siteStyles,
    theme: (style, brightness) => sketch.siteTheme(style, null, brightness),
  ),
  'spectrum': (
    styles: spectrum.siteStyles,
    theme: (style, brightness) => spectrum.siteTheme(style, null, brightness),
  ),
  'streamline': (
    styles: streamline.siteStyles,
    theme: (style, brightness) => streamline.siteTheme(style, null, brightness),
  ),
  'studio': (
    styles: studio.siteStyles,
    theme: (style, brightness) => studio.siteTheme(style, null, brightness),
  ),
  'terminal': (
    styles: terminal.siteStyles,
    theme: (style, brightness) => terminal.siteTheme(style, null, brightness),
  ),
};

/// What a theme leaves out of its own description.
Map<String, Object?> _untold(Object theme) => switch (theme) {
  AntThemeData(:final cardStyle) => {
    'pen': cardStyle?.side?.resolve(const {})?.width ?? 1,
    'shadow': (cardStyle?.shadows?.resolve(const {}) ?? const []).isEmpty
        ? 'none'
        : 'hard',
  },
  GlossThemeData() => {
    'glaze': switch (theme.glaze) {
      GlossGlaze.glossy => 'glossy',
      GlossGlaze.candy => 'candy',
      GlossGlaze.satin => 'satin',
      GlossGlaze.matte => 'matte',
      _ => 'lacquer',
    },
    'pageTexture': switch (theme.pageTexture) {
      GlossPageTexture.plain => 'plain',
      GlossPageTexture.brushed => 'brushed metal',
      GlossPageTexture.linen => 'linen',
      _ => 'pinstripes',
    },
    'wellDepth': theme.wellDepth,
    'weight': 'w${theme.textTheme.label.fontWeight?.value}',
    'family': theme.textTheme.body.fontFamily,
  },
  SpectrumThemeData(:final outlinedButtons) => {
    'otherButtons': outlinedButtons.contains(SpectrumButtonVariant.secondary)
        ? 'outlined'
        : 'filled',
  },
  NothingThemeData(:final textTheme) => {
    'titles': textTheme.headline.fontFamily == textTheme.body.fontFamily
        ? 'plain'
        : 'slab serif',
    'figures': textTheme.figure.fontFamily == textTheme.body.fontFamily
        ? 'plain'
        : 'dots',
  },
  HologramThemeData(:final textTheme) => {'type': textTheme.body.fontFamily},
  // Glass has a style in place of a theme.
  GlassStyle(:final optics, :final feel) => {
    'thickness': optics.thickness,
    'frost': optics.frost,
    'milk': optics.milk,
    'shadow': optics.shadow,
    'rim': optics.rimFilm > 0
        ? 'a film’s colours when pressed'
        : optics.rimSoftness > .5
        ? 'a soft glow'
        : 'a fine bright line',
    'touch': feel.growth == 0
        ? 'keeps its shape'
        : feel.bounciness > 1
        ? 'swings past its place, once'
        : 'stretches',
  },
  LacquerThemeData(:final textTheme) => {
    'headings': textTheme.displayTypeface.family,
    'type': textTheme.typeface.family,
  },
  MinimalThemeData(:final colors, :final components) => {
    'headings': theme.text.h1.fontFamily,
    // A raised card shows what its style and the shadows make of it.
    'cards': switch (theme.cardTreatment) {
      MinimalCardTreatment.raised => switch (components.card) {
        MinimalStyle(:final side?)
            when (side.resolve(const {})?.width ?? 0) > 0 =>
          'outlined',
        final card
            when (card?.shadows?.resolve(const {}) ?? theme.shadowSm).isEmpty =>
          'filled',
        _ => 'raised',
      },
      final its => its.name,
    },
    'mainButton':
        colors.success != colors.foreground &&
            components.primaryButton?.backgroundColor?.resolve(const {}) ==
                colors.success
        ? 'green'
        : 'the accent',
    'deleteButton':
        components.destructiveButton?.backgroundColor?.resolve(const {}) ==
            colors.muted
        ? 'red words'
        : 'red',
  },
  _ => const {},
};

Map<String, Object?> _settings(Object? value, [String at = '', int depth = 0]) {
  if (value is! Diagnosticable || value is TextStyle || depth > 5) {
    return {at: value};
  }
  return {
    for (final property in value.toDiagnosticsNode().getProperties())
      ..._settings(
        property.value is Diagnosticable
            ? property.value
            : _Told(property.value, property.toDescription()),
        at.isEmpty ? property.name! : '$at.${property.name}',
        depth + 1,
      ),
  };
}

/// A value, and the words its theme has for it.
class _Told {
  const _Told(this.value, this.words);
  final Object? value;
  final String words;
}

/// The settings of [theme] by path, each told as its look's list says.
Map<String, String?> _told(String look, Object theme) {
  final settings = {..._settings(theme), ..._untold(theme)};
  return {
    for (final fact in _facts[look]!)
      fact.path: _say(fact, settings[fact.path]),
  };
}

String? _say(_Fact fact, Object? setting) {
  final (value, told) = setting is _Told
      ? (setting.value, setting.words)
      : (setting, '$setting');
  final none = value == null || told == 'null';
  if (none && fact.or == null) return null;
  final raw = none ? fact.or! : told.replaceAll('"', '');
  final number =
      double.tryParse(raw) ?? (value is num ? value.toDouble() : null);
  String plain(double n) =>
      n == n.roundToDouble() ? '${n.round()}' : '${(n * 10).round() / 10}';
  // A corner of 16.8 px is 17 to the eye; a line of 1.75 px is not 2.
  String px(double n) => n >= 4 || n == n.roundToDouble()
      ? '${n.round()} px'
      : '${(n * 100).round() / 100} px';
  if (fact.words[raw] ?? (number == null ? null : fact.words[plain(number)])
      case final word?) {
    return word;
  }
  return switch (fact.as) {
    _As.px when value is Offset => px(value.dy),
    _As.px when number == 0 && fact.name.contains('orner') => 'square',
    _As.px when number == 0 => 'none',
    _As.px when number != null => px(number),
    _As.percent when number != null => '${(number * 100).round()}%',
    _As.number when number != null => plain(number),
    _As.density => switch (number) {
      null || 0 => 'standard',
      <= -2 => 'compact',
      < 0 => 'a little closer',
      >= 2 => 'large',
      _ => 'roomy',
    },
    _As.font => _font(raw),
    _As.radius => switch (RegExp(r'BorderRadius\.circular\((\d+)')
        .firstMatch(raw)) {
      final radius? when radius[1] != '0' => '${radius[1]} px',
      _ => 'square',
    },
    _As.colour when value is Color =>
      '#${(value.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}',
    _As.onOff => value == true ? 'on' : 'off',
    _As.motion => raw.startsWith('0:00:00.000000') ? 'none' : 'on',
    _As.pill => raw.contains('StadiumBorder') ? 'pills' : 'rounded',
    _As.expressive => none ? 'round' : 'shaped',
    _As.word => _words(raw),
    _ => null,
  };
}

/// A typeface's name as a person writes it: "Geist Mono" for GeistMono.
String _font(String family) => family
    .replaceAll(RegExp(r'^packages/\w+/'), '')
    .replaceAllMapped(
      RegExp(r'(?<=[a-z])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])'),
      (_) => ' ',
    );

/// An option's name in words: "top start" for topStart.
String _words(String raw) => raw
    .split('.')
    .last
    .replaceAllMapped(
      RegExp('(?<=[a-z])[A-Z]'),
      (m) => ' ${m[0]!.toLowerCase()}',
    );

void main() {
  test('writes what each preset changes', () {
    final used = <String>{};
    final changes = <String, Map<String, List<List<String>>>>{};
    for (final MapEntry(key: look, value: entry) in _looks.entries) {
      final own = _told(
        look,
        entry.theme(entry.styles.keys.first, Brightness.light),
      );
      for (final style in entry.styles.keys.skip(1)) {
        // Carbon's two dark themes are themselves in dark mode only, and a
        // tube glows in the dark.
        final dark = switch (look) {
          'carbon' => style != 'g10',
          'terminal' => style == 'phosphor',
          _ => false,
        };
        final its = _told(
          look,
          entry.theme(style, dark ? Brightness.dark : Brightness.light),
        );
        final differ = [
          for (final fact in _facts[look]!)
            if ((own[fact.path], its[fact.path]) case (final a?, final b?)
                when a != b)
              (fact.path, [fact.name, a, b]),
        ];
        used.addAll([for (final (path, _) in differ) '$look: $path']);
        (changes[look] ??= {})[style] = [
          for (final (_, line) in differ.take(6)) line,
        ];
      }
    }
    final all = jsonDecode(File('../looks.json').readAsStringSync()) as Map;
    expect(
      [
        for (final MapEntry(key: look, value: its) in all.entries)
          if ((its as Map)['styleFonts'] case final Map fonts)
            for (final MapEntry(key: style, value: list) in fonts.entries)
              for (final font in list as List)
                if (!changes[look]![style]!.any(
                  (line) => line.last == (font as Map)['family'],
                ))
                  '$look, $style: ${(font as Map)['family']}',
      ],
      isEmpty,
      reason: 'a style names the typeface it brings among what it changes',
    );
    // What a page says of a preset is what its picture shows.
    expect(
      [
        for (final MapEntry(key: look, value: its) in changes.entries)
          for (final MapEntry(key: style, value: lines) in its.entries)
            if (lines.any((line) => line.last == 'its own')) '$look, $style',
      ],
      isEmpty,
      reason: '"its own" says nothing',
    );
    for (final MapEntry(key: style, value: lines)
        in changes['minimal']!.entries) {
      final theme =
          _looks['minimal']!.theme(style, Brightness.light) as MinimalThemeData;
      final MinimalComponentThemes(:card, :primaryButton) = theme.components;
      if (lines.any((line) => line.last == 'green')) {
        final key = primaryButton!.backgroundColor!.resolve(const {})!;
        expect(
          HSVColor.fromColor(key).saturation,
          greaterThan(.3),
          reason: style,
        );
      }
      if (lines.any((line) => line.first == 'Cards' && line.last == 'raised')) {
        expect(card?.side?.resolve(const {})?.width ?? 0, 0, reason: style);
      }
    }
    expect(
      [
        for (final MapEntry(key: look, value: facts) in _facts.entries)
          for (final fact in facts)
            if (!used.contains('$look: ${fact.path}')) '$look: ${fact.path}',
      ],
      isEmpty,
      reason: 'no preset changes these',
    );
    const out = String.fromEnvironment('out');
    if (out.isNotEmpty) File(out).writeAsStringSync(jsonEncode(changes));
  });
}
