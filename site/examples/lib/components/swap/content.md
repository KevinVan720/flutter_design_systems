# Swap

A swap changes a word, an icon or another small piece where it stands, and its width follows.

**Use it** for the answer to a press, right where it was made, such as Copy that turns into Copied. A word that never changes is plain text.

**Use instead:**

- [Toast or snackbar](../toast/) for an answer that needs more words, or an Undo.
- [Counter](../counter/) for a number that goes up and down.
- [Work mark](../work-mark/) for the state of a piece of work.

## Follow a maker

Press Follow, and press again before it has settled: the first word comes back from where it was.

## Shared behaviour

- **Keyboard and focus.** The swap itself takes no focus. In a button, the button keeps the focus while its word changes.
- **Screen readers.** Only the new piece can be read or pressed; the old one is gone for a screen reader at once.
- **Motion.** With Reduce Motion the size changes at once.
- **Direction and type.** The two pieces share a baseline, and the text around them moves over as the width changes.
