#!/usr/bin/env bash
# check_json_contract.sh —— 结构化 --json 契约断言（草稿）
#
# 与 smoke009.sh 的 ckc（grep -qF 子串）互补：本脚本用 python3 精确解析 JSON，
# 验「字段/类型/取值/行号/三态守恒」，不验数学正确性。
# 不进判定核、不改仓库文件、零浮点、零随机；临时卷落在当前目录并 trap 清理。
#
#   LTIR_BIN=/path/to/ltir006 bash tests/check_json_contract.sh
#
set -u
ROOT="$(pwd)"
PROBE="$ROOT/.ltir_json_probe.$$.ltir"
PROBE_ERR="$ROOT/.ltir_json_probe_err.$$.ltir"
trap 'rm -f "$PROBE" "$PROBE_ERR"' EXIT

cat > "$PROBE" <<'EOF'
A: 2+2=4 -> True
V: 1/3+1/6
A: 2+2=5 -> True
V: 0/0
EOF

cat > "$PROBE_ERR" <<'EOF'
A: 2+2=4 -> True
nonsense_line
EOF

export LTIR_BIN="${LTIR_BIN:-./ltir006}"
export PROBE PROBE_ERR
python3 - <<'PY'
import json, os, subprocess, sys

BIN   = os.environ["LTIR_BIN"]
CLEAN = os.environ["PROBE"]
ERRF  = os.environ["PROBE_ERR"]
EXPECT_VER = os.environ.get("LTIR_EXPECT_VER", "0.2.1")

PASS = [0]; FAIL = [0]
def ck(name, cond, extra=""):
    if cond:
        PASS[0] += 1; print(f"  [{PASS[0]+FAIL[0]:3d}] ✓ {name}")
    else:
        FAIL[0] += 1; print(f"  [{PASS[0]+FAIL[0]:3d}] ✗ {name}  {extra}")

def run(path, *flags, ci=False):
    env = dict(os.environ)
    if ci: env["CI"] = "1"
    p = subprocess.run([BIN, "verify", path, *flags],
                       capture_output=True, text=True, env=env)
    return p.stdout, p.stderr, p.returncode

# ---- 1. 干净卷 --json ----
out, err, rc = run(CLEAN, "--json")
try:
    J = json.loads(out)
    parsed = True
except Exception as e:
    J, parsed = {}, False
    ck("--json stdout 是单条合法 JSON", False, repr(e))
if parsed:
    ck("--json stdout 是单条合法 JSON", True)
    ck("ok 为 True", J.get("ok") is True, repr(J.get("ok")))
    ck(f"version == {EXPECT_VER}", J.get("version") == EXPECT_VER, repr(J.get("version")))

    need = ["ok","lines","counts","registered","version","base","domain",
            "answers","decorations","system","choice","sig_mode","theory_sig",
            "meta_gaps","meta_rules","meta_quotes","meta_depth","meta_shapes",
            "meta_binds","meta_splits","meta_rewrites","meta_illegal",
            "meta_rejected","meta_mode"]
    miss = [k for k in need if k not in J]
    ck("顶层必需字段齐（含全部 meta_*）", not miss, f"missing={miss}")
    ck("meta_mode 缺省 strict", J.get("meta_mode") == "strict", repr(J.get("meta_mode")))

    C = J.get("counts", {})
    ck("counts 恰含三键", set(C) == {"True","False","UNDECIDED"}, repr(set(C)))
    ck("counts 值均为非负整数",
       all(isinstance(v, int) and not isinstance(v, bool) and v >= 0 for v in C.values()),
       repr(C))

    L = J.get("lines", [])
    ck("lines 是 list 且长度 == 卷物理行数(4)", isinstance(L, list) and len(L) == 4, str(len(L)))
    ck("每条 line 必含 n/file_line/state/code/tag",
       all(all(k in x for k in ("n","file_line","state","code","tag")) for x in L))
    ck("state ∈ 四值集合",
       all(x.get("state") in ("True","False","UNDECIDED","ERROR") for x in L))
    ck("code 均为字符串", all(isinstance(x.get("code"), str) for x in L))
    ck("tag 均为字符串", all(isinstance(x.get("tag"), str) for x in L))
    ck("n 连续 1..len", [x.get("n") for x in L] == list(range(1, len(L)+1)))
    ck("file_line == 真实物理行号",
       [x.get("file_line") for x in L] == list(range(1, len(L)+1)),
       repr([x.get("file_line") for x in L]))
    ck("三态守恒 sum(counts) == 非 ERROR 行数",
       sum(C.values()) == sum(1 for x in L if x.get("state") != "ERROR"),
       f"sum={sum(C.values())}")
    ck("UNDECIDED 行带 reason code",
       all(x.get("code", "").startswith("E-")
           for x in L if x.get("state") == "UNDECIDED"))
    ck("False 行带 reason code",
       all(x.get("code", "").startswith("E-")
           for x in L if x.get("state") == "False"))

    ck("--json stdout 无 \\r / \\b", "\r" not in out and "\b" not in out)
    ck("--json stdout 无额外行（单对象）", out.strip().count("\n") == 0)

# ---- 2. --tri ----
tri, _, _ = run(CLEAN, "--tri")
tl = [l for l in tri.splitlines() if l != ""]
ck("--tri 每行只含三态词", all(l in ("True","False","UNDECIDED") for l in tl), repr(tl))
ck("--tri 行数 == 非 ERROR 行数",
   len(tl) == sum(1 for x in J.get("lines", []) if x.get("state") != "ERROR"), repr(tl))
ck("--tri stdout 无 \\r / \\b / JSON 污染",
   "\r" not in tri and "\b" not in tri and "{" not in tri and "meta_" not in tri)

# ---- 3. ERROR 行 ----
eo, _, _ = run(ERRF, "--json")
try:
    E = json.loads(eo); ep = True
except Exception as e:
    E, ep = {}, False; ck("ERROR 卷 --json 可解析", False, repr(e))
if ep:
    ck("ERROR 卷 --json 可解析", True)
    el = E.get("lines", [])
    er = [x for x in el if x.get("state") == "ERROR"]
    ck("ERROR 行存在且 code 以 E- 开头",
       len(er) == 1 and er[0].get("code", "").startswith("E-"), repr(er))
    ck("ERROR 行不计入 counts",
       sum(E.get("counts", {}).values()) == sum(1 for x in el if x.get("state") != "ERROR"))
    ck("ERROR 行携带 file_line", all(isinstance(x.get("file_line"), int) for x in er))
    et, _, _ = run(ERRF, "--tri")
    ck("--tri 不输出 ERROR 行", all(l in ("True","False","UNDECIDED") for l in et.splitlines()), repr(et))

# ---- 4. CI=1 不污染结构化输出 ----
co, _, _ = run(CLEAN, "--json", ci=True)
try:
    CJ = json.loads(co); cp = True
except Exception as e:
    CJ, cp = {}, False; ck("CI=1 --json 仍是单条 JSON", False, repr(e))
if cp:
    ck("CI=1 --json 仍是单条 JSON", True)
    ck("CI=1 下 version 不变", CJ.get("version") == EXPECT_VER, repr(CJ.get("version")))
    ck("CI=1 stdout 无 \\r / \\b", "\r" not in co and "\b" not in co)

total = PASS[0] + FAIL[0]
print("-" * 47)
print(f"{PASS[0]} / {total} 项满足")
print("-" * 47)
sys.exit(1 if FAIL[0] else 0)
PY
