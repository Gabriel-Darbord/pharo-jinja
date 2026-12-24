"""Write what transformers makes of each conversation, for each model.

    python -W ignore comparison/chats.py FOLDER

FOLDER is the one of fetch.py. The answers go to FOLDER/chats.json, and the numbers
of the tokens to FOLDER/chat-tokens.json. JinjaChatComparison of the package
Jinja-Comparison reads both.
"""
import datetime
import json
import pathlib
import sys
import tempfile

from conversations import CONVERSATIONS
from tokenizers import Tokenizer, models
from transformers import PreTrainedTokenizerFast
from transformers.utils import chat_template_utils

HERE = pathlib.Path(__file__).resolve().parent
NOW = datetime.datetime(2026, 1, 3, 4, 5, 6, 789012)


class StandingClock(datetime.datetime):
    @classmethod
    def now(cls, tz=None):
        return NOW


def small_tokenizer(folder):
    """The settings of the model, with a tokenizer that knows nothing: only the text is wanted."""
    with tempfile.TemporaryDirectory() as directory:
        target = pathlib.Path(directory)
        for file in folder.iterdir():
            if file.name != "tokenizer.json":
                (target / file.name).write_bytes(file.read_bytes())
        Tokenizer(models.WordLevel({"x": 0}, unk_token="x")).save(str(target / "tokenizer.json"))
        return PreTrainedTokenizerFast.from_pretrained(target)


def kind_of(error):
    for kind in type(error).__mro__:
        if kind.__module__ in ("builtins", "jinja2.exceptions"):
            return kind.__name__


def answer(compute):
    try:
        return compute()
    except Exception as error:
        return {"error": kind_of(error), "message": str(error), "line": getattr(error, "lineno", None)}


def intervals(tokenizer, messages, options):
    """Where the parts of `{% generation %}` are in the text, counted from 1."""
    _, found = chat_template_utils.render_jinja_template(
        conversations=[chat_template_utils._normalize_chat_messages(messages)],
        chat_template=tokenizer.get_chat_template(None, options["tools"]),
        return_assistant_tokens_mask=True,
        **options,
        **{**tokenizer.special_tokens_map, **options.pop("variables", {})},
    )
    return [[start + 1, stop] for start, stop in found[0]]


def answers(tokenizer, messages, options):
    """The text, the prompt, the text up to the end of the last message, and the parts that a model writes."""
    given = {"tools": options.get("tools"), "documents": options.get("documents")}
    variables = options.get("variables", {})

    def text(**more):
        return answer(lambda: tokenizer.apply_chat_template(messages, tokenize=False, **given, **variables, **more))

    found = {"text": text(), "prompt": text(add_generation_prompt=True)}
    if messages:
        found["continued"] = text(continue_final_message=True)
    if "endgeneration" in str(tokenizer.chat_template) and isinstance(found["text"], str):
        found["intervals"] = intervals(tokenizer, messages, {**given, "variables": variables})
    return found


def tokens(tokenizer, messages, options):
    return answer(
        lambda: tokenizer.apply_chat_template(
            messages,
            tokenize=True,
            return_dict=False,
            add_generation_prompt=True,
            tools=options.get("tools"),
            documents=options.get("documents"),
            **options.get("variables", {}),
        )
    )


def main():
    folder = pathlib.Path(sys.argv[1])
    chat_template_utils.datetime = StandingClock
    chats, numbers = {}, {}
    for model in json.loads((HERE / "chat_models.json").read_text()):
        name = model["repository"].replace("/", "--")
        tokenizer = small_tokenizer(folder / "models" / name)
        chats[name] = [answers(tokenizer, messages, options) for _, messages, options in CONVERSATIONS]
        if model.get("tokens"):
            # AutoTokenizer takes the class that the settings name. For some models, GPT2Tokenizer then
            # replaces a step of tokenizer.json, and gives other numbers than the file says.
            tokenizer = PreTrainedTokenizerFast.from_pretrained(folder / "models" / name)
            numbers[name] = [tokens(tokenizer, messages, options) for _, messages, options in CONVERSATIONS]
        print(name, sum(isinstance(each["text"], str) for each in chats[name]), "texts of", len(CONVERSATIONS))
    conversations = [{"name": name, "messages": messages, **options} for name, messages, options in CONVERSATIONS]
    (folder / "chats.json").write_text(
        json.dumps({"now": NOW.isoformat(), "conversations": conversations, "models": chats}, ensure_ascii=False), encoding="utf-8"
    )
    (folder / "chat-tokens.json").write_text(json.dumps(numbers), encoding="utf-8")


if __name__ == "__main__":
    main()
