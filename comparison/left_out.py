"""Write docs/jinja-tests.md: the tests of Jinja that Pharo does not do again, and why.

    python3 comparison/left_out.py FOLDER/jinja-tests.json > docs/jinja-tests.md

The file comes from references.sh.
"""
import json
import sys

HEAD = """# Tests of Jinja that are left out

The [comparison](comparison.md) runs the tests of Jinja 3.1.6 in Python and does their
templates again in Pharo. It takes {taken} tests, with {cases} templates and expressions.
The {left} tests below are left out. A test with parameters counts once here for all of
them.

`comparison/left_out.py` writes this page."""


def main(path):
    with open(path, encoding="utf-8") as file:
        data = json.load(file)
    names = {}
    partly = {}
    reasons = {}
    for test, found in data["tests"].items():
        name = test.split("[")[0]
        names[name] = names.get(name, False) or found["cases"] > 0
        target = partly if found["cases"] else reasons
        for reason in found["reasons"]:
            target.setdefault(reason, {})[name] = True
    left = {name for name, taken in names.items() if not taken}
    print(HEAD.format(taken=len(names) - len(left), cases=len(data["cases"]), left=len(left)))
    for reason, tests in sorted(reasons.items(), key=lambda each: -len(each[1])):
        tests = [name for name in tests if name in left]
        if tests:
            print(f"\n## {reason[0].upper()}{reason[1:]}\n")
            for name in tests:
                print(f"- `{name}`")
    print("\n## Taken in part\n\nThese tests also have a template that needs something of Python. The others in the same\ntest are compared.\n")
    for reason, tests in sorted(partly.items()):
        for name in tests:
            print(f"- `{name}`: {reason}")


if __name__ == "__main__":
    main(sys.argv[1])
