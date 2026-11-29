# CAPABILITY —— LTIR 能力边界说明

> 本文是文档声明，不进判定核、不产三态、不替学界背书。已入仓。
> 依据：2026-11-29 对 `FengXiao20/ltir-push` main（`f78c3ca`，`VERSION 0.2.1`）的本地真编译真跑。
> 数字均为**实测快照**，不是承诺；每次发版应重跑后更新。

## 0. 一句话

LTIR 把「算出来的」「判出来的」「只登记下来的」分开记；**声明不是证据，不知道就弃权**。
`UNDECIDED` 表示「当前引擎没有足够能力给出可靠判定」，**不等于数学上不存在答案**。

## 1. 三分类（语义边界，不是四个运行时模块）

| 类别 | 来自哪里 | 能产出 | 典型词条 |
|---|---|---|---|
| **A 计算** | 精确 ℚ / 代数数 / 复数求值核 | 精确值、`True` / `False` | `eval`、`V:`、`A:`、`solve:`、`derive:`、`limit:`、`N:` |
| **B 判定 / 验证** | 同一求值核 + 三态 + 弃权码 | `True` / `False` / `UNDECIDED` + reason code | `A:` 声明洗涤、`ident:`、`strength_le:`、`con:` |
| **C 纯登记** | 台账层，**0 三态**，只进 `registered` / `meta_*` | 结构、指纹、缺口、证书链 | `system:` `axiom:` `preset:` `world:` `force:` `sig:` `rule:` `grammar:` `shape:` `bind:` `split:` `by:` `gap:` `quote:` `reflect:` |

**没有 D 类**：本项目**不具备形式化证明引擎**。不跑 Lean 内核、不执行 proof term、
不查 `sorryAx`、不判「证明数学上对不对」、不关闭证明目标。外部证书只验
`by:` / `translation:` / `preserves:` / `theory_sig:` 链齐不齐，**链齐也不兑换 True**。

三条硬边界：

1. `A:` 里手写 `-> True` 只作声明，引擎洗涤后自己算；`2+2==5 -> True` 回 `False`。
2. **登记了一个数学理论 ≠ 证明了这个理论的性质**（GPT 审查里最该接的一句）。
3. 计算结果**不会自动升级**成形式化证明；`quote:` 包起来也不 eval。

## 2. 真值出口

`True` / `False` 唯一来源是原判定核。元编程四工位
（`shape:` 认形状 → `bind:` 补槽位 → `rewrite:` 展开回投 → `split:` 拆账本）
只准吐**已立法词条**，自己 0 三态；`PERM_2([[1,2],[3,4]])` 出 `True 10`，
那个 `True` 是旧核算的，不是元层给的。`mode:` 缺省 `strict`，显式 `trial` 才回投。

## 3. 主动选择的边界（不是欠账）

| 边界 | 现状 | 为什么 |
|---|---|---|
| 整数精度 | checked-int64，约 \|v\| < 2^62；`2^63` 与 30 位字面量 → `UNDECIDED E-OVF` | 冻结 `core/` 十一件 + SHA 门禁，动任意精度要重签底片 |
| 浮点 | 零浮点；非特殊角 `sin(π/7)` 走 Richardson bound 弃权 | 不拿采样点冒充恒等式 |
| 无限域 | 全称量词 → 弃权码，不假装证完 | 「不判 CH / Goldbach」 |
| 展开 | `expand:` ≤ 8 δ 步；形状族只认 `NAME([[n,n],[n,n]])` | `PERM_m` 符号族、渐近下界一律 `E-SCOPE-*` |
| 验合法 ≠ 验正确 | 形状合法、`counts` 全等、回投可复原，仍不判改写数学上对不对 | `a*d-b*c` 写反照样全绿，靠 `witness:` 回归兜 |

**不取清单**：自举 / 自托管解释器 · `grammar:` 生成判定解析器 · 运行时写回码表 ·
eval 外部文件或进程 · close goal · 把 `UNDECIDED` 降级成「待证」 · 跨图搬真值 ·
自证 `Con(T)`（`E-GODEL-II`） · 卷面随机 / 计时 / 交互 / 浮点。

## 4. 与 Lean 的边界

Lean 的 tactic 生成**内核项**并被内核接受，目标可 close；LTIR 的 `split:` 只生成
**账本行**（`gap:` + `witness:` + `by:`），永不 close。差别不在「有没有 tactic」，
在**语法产物交给谁**：它交给内核，咱们交给台账。

## 5. 实测快照（as_of 2026-11-29）

| 项 | 值 |
|---|---|
| `VERSION` / `LTIR_STAMP` / `--version` | `0.2.1` / `ltir-0.2.1` / `ltir006 0.2.1` |
| `core/` SHA 门禁 | 11/11, `bad=[]` |
| `tests/smoke009.sh` | 445/445 |
| `tests/regress_bugfix.sh` | **127/127**（README 旧数 `81/81` 已于 2026-11-29 同步修复） |
| `tests/trial_rewrite.sh` | 98/98 |
| `tests/trial_meta.sh` | 31/31 |
| `tests/trial_strength.sh` | 13/13 |
| `lab_codes.tsv` | 82 物理行 / **69** 个 `^E-` 条目（两种口径都对） |
| `src/ltir006.cpp` | 3189 行（未拆分） |

> GPT 静态审查读到的 `81/81` 来自 README「Repository map」旧行，它自己已声明
> 「未本地编译、未全量测试」。**不是它测错，是现行索引没同步**。

## 6. 机器可读块

以下 JSON 可直接抽出为 `capability.json`，供外部工具读能力清单；
`tests/check_json_contract.sh` 只校验 `--json` 的**结构**，不校验数学正确性。

```json
{
  "schema": "ltir.capability/v1",
  "as_of": "2026-11-29",
  "source": "local build of main@f78c3ca, VERSION 0.2.1",
  "note": "declarative only; not a verdict, not a formal proof",
  "classes": {
    "computation": {"verdicts": ["True", "False"], "kernel": "exact rational/algebraic/complex"},
    "verification": {"verdicts": ["True", "False", "UNDECIDED"], "kernel": "same core + reason codes"},
    "registry": {"verdicts": [], "counts_as": "registered/meta_* only"},
    "proof_engine": null
  },
  "truth_source": "core only; metawords never emit True/False",
  "undecided_meaning": "engine lacks reliable capability, not mathematical nonexistence",
  "not_supported": ["arbitrary_precision", "float", "infinite_domain_universals",
    "self_hosting", "generated_parser", "runtime_code_table_write", "goal_close",
    "external_eval", "formal_proof_checking", "sorryAx_inspection"],
  "measured": {"smoke": "445/445", "regress": "127/127", "trial_rewrite": "98/98",
    "trial_meta": "31/31", "trial_strength": "13/13", "core_gate": "11/11",
    "codes_E": 69, "codes_lines": 82, "src_lines": 3189}
}
```

## 7. 不承诺终局

计算器 / 验证器 / 形式化证明系统 / 通用数学语言——**不拍**。
连「哪天定型」也不判，`UNDECIDED` 对路线图同样适用。本文随版本重跑更新，
不替代 `VERSION` 与 `LTIR_STAMP` 作为版本单一来源。
