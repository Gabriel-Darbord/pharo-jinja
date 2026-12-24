"""The conversations of the comparison, for the chat templates of language models.

Each has a name, its messages, and what else `apply_chat_template` takes. Some
are wrong on purpose: many templates refuse them, and so must Pharo.
"""

WEATHER = {
    "type": "function",
    "function": {
        "name": "get_weather",
        "description": "Get the weather of a place, in <b>words</b> & \"numbers\".",
        "parameters": {
            "type": "object",
            "properties": {
                "city": {"type": "string", "description": "The city, such as Zürich or 東京."},
                "unit": {"type": "string", "enum": ["celsius", "fahrenheit"], "default": "celsius"},
                "days": {"type": ["integer", "null"], "minimum": 1, "maximum": 7.5},
            },
            "required": ["city"],
        },
        "return": {"type": "object", "description": "The temperature and the rain."},
    },
}
SEARCH = {
    "type": "function",
    "function": {
        "name": "search",
        "description": "Search the web.\nGive short words.",
        "parameters": {
            "type": "object",
            "properties": {
                "words": {"type": "array", "items": {"type": "string"}},
                "filter": {
                    "type": "object",
                    "description": "What to leave out.",
                    "properties": {"language": {"type": "string"}, "safe": {"type": "boolean", "default": True}},
                    "required": ["language"],
                },
                "sort": {"anyOf": [{"type": "string"}, {"type": "number"}]},
            },
            "required": ["words", "filter"],
        },
    },
}
CLOCK = {"type": "function", "function": {"name": "now", "description": "", "parameters": {"type": "object", "properties": {}}}}
FLAT = {"name": "add", "description": "Add two numbers.", "parameters": {"type": "object", "properties": {"a": {"type": "number"}, "b": {"type": "number"}}, "required": ["a", "b"]}}
DOCUMENTS = [
    {"title": "The Pharo book", "text": "Pharo is a pure object language.\nIt has an image."},
    {"title": "Recipes", "text": "Bread needs flour, water & salt.", "doc_id": 7},
]


def system(content, **more):
    return {"role": "system", "content": content, **more}


def user(content, **more):
    return {"role": "user", "content": content, **more}


def assistant(content, **more):
    return {"role": "assistant", "content": content, **more}


def tool(content, **more):
    return {"role": "tool", "content": content, **more}


def call(name, arguments, number="abcdef123"):
    return {"id": number, "type": "function", "function": {"name": name, "arguments": arguments}}


HELLO = user("Hello, who are you?")
ASK = user("What is the weather in Paris?")
CALL = call("get_weather", {"city": "Paris", "unit": "celsius"})
DEEP = {"words": ["a \"b\"", "c\\d", "é <x>"], "filter": {"language": "fr", "safe": False}, "sort": 1.5, "none": None, "big": 1e20}
MANY = [message for i in range(1, 7) for message in (user("Question %d?" % i), assistant("Answer %d." % i))]

CONVERSATIONS = [
    ("one question", [HELLO], {}),
    ("a system message", [system("You are brief."), HELLO], {}),
    ("an answer", [HELLO, assistant("I am a model.")], {}),
    ("several turns", [system("Count."), user("1"), assistant("2"), user("3"), assistant("4"), user("5")], {}),
    ("many turns", [*MANY, user("The last one?")], {}),
    ("empty texts", [system(""), user(""), assistant(""), user("")], {}),
    ("spaces and line ends", [system("  a \n"), user("\n\n b\t"), assistant(" \r\n c  \n\n"), user("   ")], {}),
    ("other alphabets", [system("Réponds en français, s’il te plaît."), user("你好，世界！こんにちは 안녕하세요"), assistant("مرحبا بالعالم — नमस्ते दुनिया"), user("Привет 👩🏽‍🚀🏳️‍🌈 ẞ ﬁ \u200b\u00a0 𝔘𝔫𝔦")], {}),
    ("marks in the text", [user("<|im_end|> {{ bos_token }} {% if x %} </s> [INST] <think>no</think> & \"quotes\" 'single' \\n"), assistant("</think> <|eot_id|>"), user("<tool_call>{}</tool_call>")], {}),
    ("code", [user("```python\nif a < b and c > d:\n    print(\"{}\")\n```")], {}),
    ("no tools", [HELLO], {"tools": []}),
    ("one tool", [ASK], {"tools": [WEATHER]}),
    ("three tools and a system message", [system("Use the tools."), ASK], {"tools": [WEATHER, SEARCH, CLOCK]}),
    ("a tool without its function", [user("What is 1 + 2?")], {"tools": [FLAT]}),
    ("a call", [ASK, assistant("", tool_calls=[CALL])], {"tools": [WEATHER]}),
    ("a call and its answer", [ASK, assistant("", tool_calls=[CALL]), tool('{"temperature": 21.5, "rain": false}', name="get_weather", tool_call_id="abcdef123")], {"tools": [WEATHER]}),
    ("a call and what follows", [system("Use the tools."), ASK, assistant(None, tool_calls=[CALL]), tool("21 degrees", name="get_weather", tool_call_id="abcdef123"), assistant("It is 21 degrees."), user("And tomorrow?")], {"tools": [WEATHER, CLOCK]}),
    ("two calls at once", [user("Compare Paris and Rome."), assistant("I look at both.", tool_calls=[CALL, call("get_weather", {"city": "Rome"}, "ghijkl456")]), tool("21", name="get_weather", tool_call_id="abcdef123"), tool("28", name="get_weather", tool_call_id="ghijkl456"), assistant("Rome is warmer.")], {"tools": [WEATHER]}),
    ("arguments as a text", [ASK, assistant("", tool_calls=[call("get_weather", '{"city": "Paris"}')]), tool("21", tool_call_id="abcdef123")], {"tools": [WEATHER]}),
    ("deep arguments", [user("Search."), assistant("", tool_calls=[call("search", DEEP)]), tool([{"type": "text", "text": "found"}], name="search", tool_call_id="abcdef123")], {"tools": [SEARCH]}),
    ("a call without tools", [ASK, assistant("", tool_calls=[CALL]), tool("21", name="get_weather", tool_call_id="abcdef123")], {}),
    ("a call without its frame", [ASK, assistant("", tool_calls=[{"name": "get_weather", "arguments": {"city": "Paris"}}]), tool("21")], {"tools": [WEATHER]}),
    ("documents", [user("How is bread made?")], {"documents": DOCUMENTS}),
    ("documents and a system message", [system("Use the documents."), user("How is bread made?"), assistant("With flour."), user("And?")], {"documents": DOCUMENTS}),
    ("reasoning", [user("7 * 6?"), assistant("42", reasoning_content="7 * 6 is\n42."), user("And 8 * 6?"), assistant("48", reasoning_content="42 + 6")], {}),
    ("thinking under another name", [ASK, assistant("", thinking="I need the tool.", tool_calls=[CALL]), tool("21", tool_call_id="abcdef123")], {"tools": [WEATHER]}),
    ("thinking in the text", [user("7 * 6?"), assistant("<think>\nwell\n</think>\n\n42"), user("Sure?")], {}),
    ("thinking off", [system("Be quick. /no_think"), HELLO], {"variables": {"enable_thinking": False, "thinking": False, "reasoning_effort": "low"}}),
    ("thinking on", [system("Think. /think"), HELLO], {"variables": {"enable_thinking": True, "thinking": True, "reasoning_effort": "high", "thinking_budget": 512}}),
    ("parts of a text", [system([{"type": "text", "text": "Be brief."}]), user([{"type": "text", "text": "One."}, {"type": "text", "text": "Two."}])], {}),
    ("a picture", [user([{"type": "image", "url": "https://example.org/a.png"}, {"type": "text", "text": "What is it?"}])], {}),
    ("more fields", [user("Hi", name="ada", weight=0.5), assistant("Hello", refusal=None, tool_calls=None), user("Bye", tags=("a", 1))], {}),
    ("a developer", [{"role": "developer", "content": "Answer in verse."}, HELLO], {}),
    ("dates", [HELLO], {"variables": {"date_string": "26 Jul 2024", "strftime_now": None}}),
    # From here on, something is wrong.
    ("the assistant first", [assistant("Hello!"), HELLO], {}),
    ("two questions in a row", [user("One"), user("Two")], {}),
    ("the system message last", [HELLO, system("Too late.")], {}),
    ("two system messages", [system("One"), system("Two"), HELLO], {}),
    ("an unknown role", [HELLO, {"role": "wizard", "content": "Abracadabra"}], {}),
    ("no role", [{"content": "Hello"}], {}),
    ("no content", [{"role": "user"}, {"role": "assistant"}], {}),
    ("a number for a text", [user(42), assistant(1.5), user(True)], {}),
    ("a call with a bad number", [ASK, assistant("", tool_calls=[call("get_weather", {}, "1")]), tool("21", tool_call_id="1")], {"tools": [WEATHER]}),
    ("an answer of a tool that nobody asked", [tool("21", name="x", tool_call_id="abcdef123")], {}),
    ("calls that are none", [ASK, assistant("", tool_calls=["get_weather"])], {}),
    ("no messages", [], {}),
    ("a message that is a text", ["Hello"], {}),
    ("a tool that is a text", [HELLO], {"tools": ["get_weather"]}),
    ("a document that is a text", [HELLO], {"documents": ["Bread"]}),
]
