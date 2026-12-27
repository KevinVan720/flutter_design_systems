## The idea

The app steps back so that the work stands out. The frame is grey, the panels are white, and headings are black. Colour is for what people make in the app, and for the one button a page is for.

The shape says what a control does. A pill decides something, such as Save or Publish. A square box is a tool, such as Bold or Filter.

## When to use it

**Use it** for an app that people create or manage things in, such as an editor, a library of pictures or a place where a team reviews work.

**Use instead:**

- [IBM Carbon](../carbon/) for dense pages of data with square corners and thin lines.
- [Fluent](../fluent2/) for an app that should feel at home on Windows.
- [Minimal](../minimal/) for the same calm page with smaller controls and hairlines.

## Two sizes

Spectrum draws every part for a pointer, and a quarter larger for a finger. A phone and a tablet get the larger size, a desktop the smaller one. You can set it for the whole app:

```dart
SpectrumThemeData.light(scale: SpectrumScale.large)
```

Many parts also have a `size` from `SpectrumSize.xs` to `SpectrumSize.xl`. Use small ones in a panel and large ones where a page has little else.

## Choose the accent

The accent is blue at first. Take one of the eighteen hues, or a colour of your own:

```dart
SpectrumThemeData.light(accent: SpectrumHue.indigo)

SpectrumThemeData.light(accentColor: const Color(0xFF7A3FF2))
```

Checkboxes, switches and sliders are black when they are on, so that they don't compete with the work. Set `emphasized: true` on the ones that matter most, and they take the accent.

## Work with an agent

`SpectrumPromptField` is where people write to an agent. Soft colours lie in it, and they move while the agent works. They leave while someone writes.

```dart
SpectrumPromptField(
  hintText: 'Ask about the film',
  sendLabel: 'Send',
  onSubmitted: ask,
  isGenerating: working,
  stopLabel: 'Stop',
  onStop: stop,
)
```

`SpectrumPixelLoader` shows what an agent is doing with small pictures made of squares.
