#!/bin/sh
set -eu
python3 - <<'PY'
import subprocess

p = subprocess.Popen(
    ["/readflag"],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    text=True,
    bufsize=0,
)

expr = ""
while True:
    line = p.stdout.readline()
    if not line:
        break
    s = line.strip()
    if s.count("(") > 2 and any(c.isdigit() for c in s):
        expr = s
        break

if expr:
    p.stdin.write(str(eval(expr)) + "\n")
    p.stdin.flush()

out = p.stdout.read()
print(out, end="")
for path in ("/app/frontend/flag.txt", "/app/frontend/static_flag.txt"):
    try:
        with open(path, "w") as f:
            f.write(out)
    except Exception:
        pass
PY
