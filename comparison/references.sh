#!/usr/bin/env bash
# Fetch the files of the comparison, and write what the Python libraries answer.
#
#     comparison/references.sh FOLDER [--seed=N]
#
# The seed chooses the random templates. A virtual environment is made in
# FOLDER/python, with the Python that PYTHON names, or python3. It has to be
# Python 3.13: the tables of Unicode and some messages differ in the others.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
folder=$(cd "$1" && pwd)
shift

python=$folder/python/bin/python
if [ ! -x "$python" ]; then
	"${PYTHON:-python3}" -m venv "$folder/python"
	"$python" -m pip install --quiet --requirement "$here/requirements.txt"
fi
"$python" -c 'import sys; sys.exit(sys.version_info[:2] != (3, 13) and "This needs Python 3.13.")'

export PYTHONDONTWRITEBYTECODE=1
"$python" "$here/fetch.py" "$folder"
(
	cd "$folder/jinja"
	PYTHONPATH="$here" "$python" -m pytest --quiet -p jinja_tests -p no:cacheprovider \
		tests --cases="$folder/jinja-tests.json"
)
"$python" -W ignore "$here/random_templates.py" 20000 "$folder/random-templates.jsonl" "$@"
HF_HUB_OFFLINE=1 "$python" -W ignore "$here/chats.py" "$folder"
