# Changelog

## Unreleased

- Render the templates of Jinja 3.1.6, with all its statements, filters, tests and
  functions. The asynchronous part is left out.
- See Pharo objects as the values of Python, and print them in the same way.
- Load templates from files, from a dictionary or from a block, with inheritance,
  `include` and `import`.
- Escape for HTML by default, allow no message to the objects of the program, and
  limit the time, the memory and the size of a rendering.
- Translate texts with the tag `trans`, and add the tags `do`, `break`, `continue`
  and `debug` as extensions.
- Render conversations with the chat templates of language models, as
  `apply_chat_template` of `transformers` 5.27.1.
- Tell which variables, templates, filters and functions a template needs.
- Show templates, errors and conversations in the inspector, and the line of the
  template in the debugger.
- Compare the results with Python on the tests of Jinja, on random templates and on the
  chat templates of models.
