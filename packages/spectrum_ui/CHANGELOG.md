## 0.1.0

The first release of the Adobe Spectrum look: grey frames round white panels, black headings, pills that decide and boxes
that work.

- `SpectrumApp` and `SpectrumThemeData`, light and dark, with Spectrum's colours, its two sizes for pointer and finger,
  and the typefaces Frame Sans and Frame Code.
- `SpectrumApp.router` for a router, `SpectrumScaffold.branches` with a navigator for each place, and `SpectrumHost` for
  an app that stands on another app widget.
- The theme takes your accent, corners, scale and typeface. A `SpectrumStyle` changes one kind of part, or one part.
- The parts of Spectrum 2 on ui_core's behaviours, the prompt field with its light and the charts among them, and the
  parts an app needs beside them, such as a board, mentions and an image viewer. The README lists them; each has a page
  with an example in the docs.
- Every part works by finger, pointer, keyboard and screen reader, from right to left and at 200 % text, and follows
  Reduce Motion and Increase Contrast.
