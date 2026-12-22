"""Keep testing over-admission, including the original crashing mutant."""
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def check():
    contract = json.loads((ROOT / "verification/contract.json").read_text())
    before, after = contract["overcommitMutant"]
    if before != "    if p.active >= p.limit { return -1; }" or after != before.replace(">=", ">"):
        raise ValueError("Unexpected overcommit mutation")
    model = (ROOT / "verification/model.k").read_text()
    expected = "assert(async_pool::pending_count(p) == cnt - n);"
    if model.count(expected) != 1:
        raise ValueError("Missing queue conservation assertion")
    line = model[:model.index(expected)].count("\n") + 1
    with tempfile.TemporaryDirectory(prefix="pool-obligation-") as folder:
        d = Path(folder)
        (d / "verification").mkdir()
        for name in ("async_pool.k", "k.kcl", "k.lock", "verification/model.k"):
            shutil.copyfile(ROOT / name, d / name)
        source = d / "async_pool.k"
        body = source.read_text()
        if body.count(before) != 1:
            raise ValueError("Expected one admission guard")
        for mutant in (False, True):
            if mutant:
                source.write_text(body.replace(before, after))
            executable = d / ("overcommitted" if mutant else "normal")
            subprocess.run(["k", "build", "--debug", "--offline", "--locked", "-o", str(executable),
                            "verification/model.k"], cwd=d, timeout=240, check=True)
            run = subprocess.run([str(executable)], cwd=d, capture_output=True, timeout=10, text=True)
            rows = re.findall(r"^(\d+) ([01]) ([01]) ([01])$", run.stdout, re.M)
            if not mutant:
                if run.returncode or len(rows) != 256 or any(i != str(n) or a != b or c != "1" for n, (i, a, b, c) in enumerate(rows)):
                    raise ValueError("The complete 256-case oracle failed")
            elif not run.returncode or f"assert failed (verification/model.k:{line})" not in run.stderr:
                raise ValueError(("Missing overcommit counterexample", run.returncode, run.stderr[-300:]))
            else:
                print(f"Overcommit detected by queue conservation at model.k:{line}")


if __name__ == "__main__":
    check()
