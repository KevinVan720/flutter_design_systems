# Over the page

## `showMinimalDialog`

Opens a dialog and waits for its answer.

`showMinimalDialog<T>(context, …)` gives `Future<T?>`: Raise the dialog `builder` returns over the whole app and wait for its answer: what the route is popped with, null when the scrim or Escape dismisses it.

- `BuildContext context`
- `required WidgetBuilder builder`
- `bool isAlert = false`
- `bool? barrierDismissible`
- `bool useRootNavigator = true`

## `MinimalComposer`

The field a message is written in, growing line by line.

`MinimalComposer(…)`

- `TextEditingController? controller`: The draft; null keeps one of its own.
- `String? hintText`: Unstated, "Message" (messages) or "Leave a comment…" (assistant).
- `ValueChanged<String>? onSend`: Sends the trimmed draft; the field then clears itself.
- `bool sendOnEnter = true`: Whether Enter on a computer's keyboard sends, as in a messenger, and Shift+Enter starts a line.
- `VoidCallback? onAttach`: Opens a file picker: the attach control; null hides it.
- `VoidCallback? onVoice`: Starts a voice message: the microphone in an empty draft; null hides it.
- `VoidCallback? onDictate`: Starts dictation into the draft (assistant); null hides it.
- `VoidCallback? onStop`: Stops a streaming reply: the send seat while `busy`.
- `VoidCallback? onModel`: Opens the model or visibility choice behind the `model` pill; null hides the pill.
- `VoidCallback? onRemoveAttachment`: Removes the `attachment` chip.
- `String? attachment`: A file riding with the draft, shown as a chip above the text.
- `String? model`: The assistant toolbar's pill label (a model, a visibility); the pill shows when this and `onModel` are both set.
- `bool busy = false`: A reply is streaming: send becomes stop.
- `bool enabled = true`: False dims the whole box once and takes no text, taps or focus; its controls leave the semantics tree, the field announcing it disabled.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `MinimalComposerVariant variant = MinimalComposerVariant.messages`: Its register: messages (a chat) or assistant.
- `Widget? action`: A flow-owned action in the send seat (usually a `MinimalComposerAction`); it owns its own enabled state.
- `ValueChanged<String>? onChanged`: Reports each edit of the draft.
- `FocusNode? focusNode`
- `String? suggestion`: How the draft could go on, whole (as `MinimalTextField.suggestion`).

## `MinimalHoldToConfirm`

A button that fills while it is held, for what can't be undone.

`MinimalHoldToConfirm(…)`

- `required String label`: The words on the button: what holding does.
- `required RawConfirmCallback? onConfirm`: Called once it is full; null turns it off.
- `Duration duration = const Duration(milliseconds: 1100)`: How long it is held.
- `String? workingLabel`: The words while `onConfirm`'s Future runs; null: "Working".
- `String? doneLabel`: The words once it is done; null: "Done".
- `Widget? icon`: The glyph before the words; null: none.
- `bool isDestructiveAction = false`: Whether it deletes something: its words, and what fills it, are in the destructive colour.
- `RawConfirmErrorCallback? onError`: Hears what `onConfirm` failed with; null: Flutter's error report does.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`MinimalComposerVariant`: `messages`, `assistant`
