# Inspector and debugger

Load the default group. It has the package `Jinja-Inspector`, which adds these panes.

| Inspect | Pane | What it shows |
| --- | --- | --- |
| a `JinjaTemplate` | Source | the text of the template |
| | Parts | the tree of its statements and expressions, with their lines |
| | Needs | the variables, templates, filters, tests and functions that it uses |
| a `JinjaEnvironment` | Functions, Globals | what a template can use |
| a `JinjaError` | Template | the template, with the line of the error marked |
| a `JinjaContext` | Variables | the variables of a rendering |
| a `JinjaChatTemplate` | Source | the text of the template of a model |
| a `JinjaConversation` | Text, Messages | the text for the model, and the messages |

## An error while you debug

When a template fails, the debugger opens as for any other error. Its title starts with the
line of the template.

To see where in the template it is, take the method `runIn:` or `valueIn:` of a node in
the stack, and inspect the argument `aFrame`. The pane *Template* shows the template with
the line that runs. The receiver of the methods of `JinjaRun` has the same pane.

An error in one of your own filters or objects opens the debugger where it happened, and
the template is further down in the same stack.
