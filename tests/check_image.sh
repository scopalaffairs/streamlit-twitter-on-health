#!/bin/sh
# Regression check for the image CVEs (pillow CVE-2026-112393/-112398/-112403/-112900/-96639,
# all fixed in 13.0.0) and pyarrow (CVE-2026-111497, fixed in 26.0.1): build the image like the server does and assert the installed versions.
# Usage: tests/check_image.sh   (needs docker)
set -eu
cd "$(dirname "$0")/.."

docker build --platform linux/amd64 -q -t sec-streamlit:check . >/dev/null
docker run --rm --platform linux/amd64 sec-streamlit:check python -c '
import importlib.metadata as m, sys
v = tuple(int(x) for x in m.version("pillow").split(".")[:3])
print("pillow", m.version("pillow"), "python", sys.version.split()[0])
assert v >= (13, 0, 0), "pillow < 13.0.0 is affected"
a = tuple(int(x) for x in m.version("pyarrow").split(".")[:3])
print("pyarrow", m.version("pyarrow"))
assert a >= (26, 0, 1), "pyarrow < 26.0.1 bundles a vulnerable brotli (CVE-2026-111497)"
import pandas, pyarrow
pyarrow.Table.from_pandas(pandas.read_csv("data-final/melted_who.csv") if __import__("os").path.exists("data-final/melted_who.csv") else pandas.DataFrame({"a": [1]}))
import streamlit, plotly.express  # app imports cleanly with the pinned set
'
docker run --rm --platform linux/amd64 sec-streamlit:check sh -c "python -m ensurepip >/dev/null && python -m pip check"
echo OK
