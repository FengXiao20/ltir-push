#!/usr/bin/env python3
"""diff_fractions.py —— 仓外差分对照（草稿，不进仓库回归套件）

用 Python fractions.Fraction（任意精度）对照 LTIR 的精确 ℚ 求值。

三条限定，别越界：
  1. 随机只发生在**生成脚本侧**，固定 seed 保证可复现；卷面/引擎侧仍是零随机、确定性。
  2. 只在 checked-int64 安全范围内比数值。超界时 LTIR 弃权是**设计**，不是 mismatch，
     单独一组只验弃权形态，不比 Fraction 数值。
  3. 不联网、不读项目外部文件（只调 LTIR_BIN）、不写仓库、不进判定核、不产三态。

    LTIR_BIN=/path/to/ltir006 python3 tools/diff_fractions.py [N]
"""
from fractions import Fraction
import os
import random
import subprocess
import sys

BIN = os.environ.get("LTIR_BIN", "./ltir006")
N = int(sys.argv[1]) if len(sys.argv) > 1 else 200
SEED = 20261129
rng = random.Random(SEED)

MAX_P, MAX_Q = 60, 20           # 项值上界，连乘 5 项仍远小于 |v| < 2^62
OPS = ["+", "-", "*", "/"]


def eval_ltir(expr: str) -> str:
    p = subprocess.run([BIN, "eval", expr], capture_output=True, text=True)
    return p.stdout.strip()


def parse_rational(s: str):
    """只接受整数 / 有限分数；拒绝浮点与科学计数。"""
    if not s or any(c in s for c in (".", "e", "E", "√", "i", "∞")):
        return None
    try:
        return Fraction(s)
    except (ValueError, ZeroDivisionError):
        return None


def gen_expr():
    """构造 (((t0 op t1) op t2) ...) —— 全括号，避开优先级歧义。"""
    k = rng.randint(2, 5)
    terms = []
    for _ in range(k):
        p = rng.randint(-MAX_P, MAX_P)
        q = rng.randint(1, MAX_Q)
        terms.append(Fraction(p, q))
    expr = f"({terms[0].numerator}/{terms[0].denominator})"
    acc = terms[0]
    for t in terms[1:]:
        op = rng.choice(OPS)
        if op == "/" and acc == 0:
            op = "+"                      # 脚本侧避免除零，不喂给引擎
        if op == "/" and t == 0:
            op = "+"
        lit = f"({t.numerator}/{t.denominator})"
        expr = f"({expr}{op}{lit})"
        try:
            acc = {"+": lambda a, b: a + b,
                   "-": lambda a, b: a - b,
                   "*": lambda a, b: a * b,
                   "/": lambda a, b: a / b}[op](acc, t)
        except ZeroDivisionError:
            return None, None
    return expr, acc


def main():
    ok = mismatch = abstain = skipped = 0
    bad = []

    for i in range(N):
        expr, want = gen_expr()
        if expr is None:
            skipped += 1
            continue
        got_raw = eval_ltir(expr)
        if got_raw.startswith("UNDECIDED") or got_raw.startswith("ERROR"):
            abstain += 1                  # 超界弃权：合法，不比数值
            continue
        got = parse_rational(got_raw)
        if got is None:
            mismatch += 1
            bad.append((expr, repr(got_raw), str(want)))
            continue
        if got == want:
            ok += 1
        else:
            mismatch += 1
            bad.append((expr, str(got), str(want)))

    # 溢出组：只验弃权形态，不比 Fraction 数值（任意精度那边能算，这边按设计弃权）
    over = ["999999999999999999999999999999+1", "2^63", "10^30*10^30"]
    over_ok = 0
    for e in over:
        r = eval_ltir(e)
        if r.startswith("UNDECIDED") or r.startswith("ERROR"):
            over_ok += 1
        else:
            bad.append((e, f"OVERFLOW-NOT-ABSTAINED {r}", "弃权"))

    # 零浮点检查
    float_hits = [b for b in bad if b[1] and any(c in b[1] for c in (".", "e+", "e-"))]

    print(f"seed={SEED}  N={N}  LTIR_BIN={BIN}")
    print(f"数值一致      : {ok}")
    print(f"不一致        : {mismatch}")
    print(f"超界弃权(合法): {abstain}")
    print(f"脚本侧跳过    : {skipped}")
    print(f"溢出组弃权    : {over_ok}/{len(over)}")
    print(f"浮点泄漏      : {len(float_hits)}")
    if bad:
        print("--- 明细（前 10）---")
        for e, g, w in bad[:10]:
            print(f"  {e}\n    got={g}  want={w}")
    print("-" * 47)
    total = ok + mismatch
    print(f"{ok} / {total} 数值差分一致（超界/跳过不计入分母）")
    print("-" * 47)
    return 1 if (mismatch or over_ok != len(over) or float_hits) else 0


if __name__ == "__main__":
    sys.exit(main())
