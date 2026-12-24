"""Fetch the files of the comparison, each at its pinned revision.

    python3 comparison/fetch.py FOLDER

- FOLDER/jinja: the tests of Jinja, from its own repository.
- FOLDER/models/OWNER--NAME: the chat template and the settings of each model in
  chat_models.json, and the tokenizer of those whose token numbers are compared.

These files belong to others, under the licence that chat_models.json names, so they
are fetched for each comparison and are not in this repository. A file that is
already there is not fetched again. Only the standard library is needed.
"""
import concurrent.futures
import io
import json
import pathlib
import sys
import tarfile
import urllib.request

HERE = pathlib.Path(__file__).resolve().parent
JINJA = "15206881c006c79667fe5154fe80c01c65410679"  # the commit of the tag 3.1.6


def bytes_of(url):
    request = urllib.request.Request(url, headers={"User-Agent": "python-urllib"})
    with urllib.request.urlopen(request, timeout=300) as answer:
        return answer.read()


def fetch_jinja(target):
    if target.exists():
        return
    archive = bytes_of(f"https://github.com/pallets/jinja/archive/{JINJA}.tar.gz")
    partial = target.with_suffix(".partial")
    with tarfile.open(fileobj=io.BytesIO(archive), mode="r:gz") as files:
        files.extractall(partial, filter="data")
    next(partial.iterdir()).rename(target)
    partial.rmdir()
    print("fetched", target)


def fetch_model(folder, model):
    target = folder / model["repository"].replace("/", "--")
    target.mkdir(parents=True, exist_ok=True)
    for name in model["files"]:
        if not (target / name).exists():
            content = bytes_of("https://huggingface.co/%s/resolve/%s/%s" % (model["repository"], model["revision"], name))
            partial = target / (name + ".partial")
            partial.write_bytes(content)
            partial.rename(target / name)
    print("fetched", target)


def main():
    folder = pathlib.Path(sys.argv[1])
    folder.mkdir(parents=True, exist_ok=True)
    fetch_jinja(folder / "jinja")
    models = json.loads((HERE / "chat_models.json").read_text())
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        for _ in pool.map(lambda model: fetch_model(folder / "models", model), models):
            pass


if __name__ == "__main__":
    main()
