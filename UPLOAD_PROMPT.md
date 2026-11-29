# 上传提示词（0.2.1 重出版）

> 这份是**接手 / 核验型**提示词，不再有「几份包顺序覆盖」。
> 原因：`0.2.1` 已转正进 main，`VERSION` / `LTIR_STAMP` / `--version` 三处均为 `0.2.1`，
> 五词四专码、arrow-tail 全禁版、两卷代数复杂性全部已入仓。旧提示词写的是
> 「三包顺序覆盖 / `0.1.1` / regress 117 / trial_meta 24」，基底已换，继续用会把版本盖回去。

---

按你已有的仓库记忆继续，不重述背景、不重新介绍项目。

以 **当前 main 为准**（我这边可能又推过东西）。先拉下来核 `VERSION` / `LTIR_STAMP`
与最新 commit；若与你记忆里的基底不一致，先停下报差异，别凭记忆硬改。
当前已知基线：main@`f78c3ca`，`VERSION 0.2.1`，`LTIR_STAMP ltir-0.2.1`。

**没有需要应用的替换包。** 直接 clone / pull 后真编译真跑，不要去找 zip、不要重放三包顺序覆盖。

## 应用后必须真跑的验收

```bash
rm -rf "$HOME/ltir_lab"     # 重搬守卫不盖 src/value.hpp，换基底必清
make clean && make
bash tests/smoke009.sh
bash tests/regress_bugfix.sh
bash tests/trial_rewrite.sh
bash tests/trial_meta.sh
bash tests/trial_strength.sh
bash tests/check_json_contract.sh
bash ./ltir.sh
```

逐条回报实测数字：

- 门禁 `RUN_core_sha.txt` **11/11**、`bad=[]`；`core/` 十一件逐文件哈希一致
- 编译 `g++ -std=c++17 -O2 -Wall -Wextra -I core/include` → OK、无警告
- SMOKE **445/445** · regress **127/127** · trial_rewrite **98/98**
  · trial_meta **31/31** · trial_strength **13/13** · selftest **6/6** · `bash -n` 全 sh OK
- `--version` / `VERSION` / `LTIR_STAMP` 均为 `0.2.1`；`--json` 的 `version` 字段同值
- `lab_codes.tsv`：**82 物理行 / 69 个 `^E-` 条目**，历史行未动；
  末尾四专码 `E-SHAPE-UNKNOWN` / `E-REWRITE-ARITY` / `E-REWRITE-CONFLICT` /
  `E-REWRITE-REDEEM` 已立法，不是候选
- `CI=1` → stdout 单条 JSON、零 `\b` 零 `\r`；`--tri` 每行只含三态词，不被台账污染；
  `--json` 的 `meta_*` 字段齐、`file_line` 等于真实物理行号
- demo `20/3/1` · `con: ZFC -> ZFC` → `E-GODEL-II`；
  `strength_le:` → `E-STRENGTH-NOCERT`；`V: 0/0` → `E-INDETERMINATE`；
  `shape:/bind:/rewrite:/split:/mode:` 五词已立法，`mode:` 缺省 `strict`
- `fixtures/algebraic_complexity.ltir` 零三态；
  `fixtures/algebraic_complexity_instances.ltir` 5 True（10 / 1 / 5/2i / 6 / 2）

## 本期待办（唯一允许的文档改动）

`README.md:153` 的 `regress_bugfix.sh (81/81)` 是 0.1.1 时代旧数，改成 `127/127`
并补 `trial_rewrite.sh (98/98)`；`META_KEYWORDS.md:3` / `NEXT_VERSION_DRAFT.md:3`
各加一行「现行状态 / 归档」注记，**保留原历史数字不改**。
其余 `QUICK_TOUR.md` 的 `69/69`、`PATCH_*.md`、`RUNRESULT.md` 全是历史沿革，
**禁止全局替换**。精确清单见 `DOC_SYNC.md`，唯一命中断言必须过。

另收两份新文档草稿：`CAPABILITY.md`（三分类 + 不取清单 + 机器可读块）
与 `tests/check_json_contract.sh`、`tools/diff_fractions.py`（仓外差分）。
三者都不进判定核。

## 硬约束

- **不推进** `VERSION` / `LTIR_STAMP`，不打 tag，不带 beta/RC/experimental，单主干 main
- `core/` 十一件与 `RUN_core_sha.txt` 一字不动，不重签底片，不引入任意精度
- `lab_codes.tsv` **本轮零 append**；不重立已收编的四专码，也不补实现到历史候选码
- 不改 stdout/stderr 契约、不新增判定核；无浮点 / 卷面随机 / 交互 / 计时
- `quote:` 不 eval、不 eval 外部文件或进程；`grammar:` 只登记形状，不生成解析器
- `expand:` 仍是 δ 展开（≤ 8 步），**不兼职改写**；`rewrite:` 只吐已立法词条、自己 0 三态
- `split:` 只拆成 `gap:` + `witness:` + `by:`，**不 close goal**；手写 `->` 尾巴一律给码
- 不夹带自举 / 自托管解释器 / 运行时写回码表 / 跨图搬真值 / 自证 `Con(T)` / Lean 桥接读外部文件
- SMOKE 与 regress 里有若干条**期望码同步过**（`E-GODEL-II` / `E-STRENGTH-NOCERT` /
  arrow-tail 全禁），所以是「全绿且断言同步」，**不是逐字零回归，别当成回退去还原**
- 验的是**合法**不是**正确**：改写数学上对不对仍不判，靠 `witness:` 回归兜

## 交付

回报上面验收数字 + `git status` / diff 三步结果即可；**不要再生成第四份包**，
不要重写教程，不要顺手冲 0.3.0。任何一条验收不绿，先报差异别强推。
