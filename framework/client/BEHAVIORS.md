# Root-local behaviors

[H09](../../roadmap/11-interactivity.md#h09-attach-typed-blood-behaviors-to-existing-markup)
adds a private [lifecycle](behavior.blood), [portable tests](behavior_tests.blood)
and [native tests](behavior_native_tests.blood). The v1 Wasm exports are
unchanged. The [native adapter](../../tools/webkit/extension/behavior.blood)
provides DOM and timer effects in the dedicated Linux WebKitGTK host.

For independent controls on fixed pages in ordinary Chromium, see the
[Wasm island starter](../web/ISLANDS.md). It shares the interaction
registry with behaviors and uses a separate module interface.

`title_feedback()` declares an input action on the local `title` field
and a text output named `feedback`. Its default delay is 80 ms.
The hint and the Wasm title export call the same bounded decision,
which delegates to `journal_rules.check_title`. A blank title displays
“Enter a title.” Invalid UTF-8 and input above 1,024 bytes clear the
hint. The server still decides whether to save the form.

## Binding a host

1. Register each `Behavior` in Blood. Pass the declarations, local
   `LocalTarget` keys and kinds, and the editable view location to
   `check_behaviors`. A `BehaviorIssue` identifies the view, key and
   problem. Pair an `Input` event on an `Input` target with
   `TitleFeedback` or a `Click` on a `Button` with `Clear`.
   Both require an `Output`. Keep action selection in typed code.
2. Create one `Behaviors {}` per document. Keep that owner for the
   document lifetime. Call `connect_behavior(mut page, root, spec, targets, view)`
   for each mounted root. The adapter supplies a nonzero node identity
   distinct from the HTML id. A root owns one declaration. Repeated
   discovery of the same binding returns its existing `Listener`.
   Two forms can reuse identical keys.
3. Provide `BehaviorDom` to install and remove each listener, read a
   current field within its root, call the host's title rule with
   `hint` and set the output's text content. Journal's [view binding](../journal/app/interactions/title_feedback.blood)
   emits the root and two local targets only when a client asset exists.
   Use the view's localized blank message for an empty title.
   Reject a detached or replaced target. Installations returning false
   must leave no handler behind.
4. Forward events to `behavior_input(mut page, listener, event)`.
   The page calls `BehaviorClock.schedule` and cancels superseded work.
   Invoke `fire_behavior(mut page, timer)` only after the scheduling call
   returns and the one-shot delay expires. The page checks the mount
   and revision before reading the current field. The timer holds no
   field contents.
5. Call `disconnect_behavior(mut page, listener)` when removing a root
   or replacing its targets. Connect the replacement separately. Old
   callbacks cannot update a replacement that reuses the same node
   identity. Finish with `dispose_behaviors(mut page)` to release any
   remaining listeners and timers.

These actions have no submission, filesystem or networking capability.
Keep native form submission available even when the host cannot mount
the behavior.

## Verification

From `framework/`, run the portable assertions on the VM, then the
native suite with exact call counts and a manually advanced clock.

```sh
blood test --engine vm client/behavior_tests.blood
blood test --engine native client/
```

The [browser test](../../tools/webkit/README.md#exercise-two-local-title-behaviors)
uses an input and a textarea in separate forms with the same target names.
It also exercises observer cleanup when the owner disappears but its
input stays on the page.
