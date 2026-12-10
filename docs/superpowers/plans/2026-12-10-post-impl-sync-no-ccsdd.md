# ⑧ 記録経路（cc-sdd なし）Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 設計書の記録経路・生成物・まだない成果物・再開と完了の順序を、tanuki-spec-design 手順6a と FLOW ⑧ に反映する。

**Architecture:** 手順6aの正本は SKILL.md。cc-sdd 経路の本文（6a-1 の分岐1〜5）は変えず、その前に「経路の選び方」、後ろに「記録経路」の小見出しを足す。共通手順（2〜6・完了条件）は設計書の3点だけ追記する。FLOW.md は1行と1文だけ。

**Tech Stack:** Markdown のみ。検証は既存の `tests/test_docs_sync.py`（unittest）。

**Spec:** `docs/superpowers/specs/2026-12-10-post-impl-sync-no-ccsdd-design.md`

## Global Constraints

- cc-sdd 経路の入口・検証・候補の出し方は変えない（設計書「目標・非目標」）
- 起動テンプレートの行は SKILL.md と TEMPLATES.md で完全一致（`test_startup_template_matches_between_skill_md_and_templates_md`）
- FLOW.md には手順を複製しない。6a へのリンクだけ
- コミットは1行・日本語・Gitmoji、Co-Authored-By なし

## Review Focus

- 記録経路の入力にテスト結果しか無い（完了の根拠が無い）案件 → 入力不足か、ユーザーの明示で進む
- 起点に別ブランチのコミットを渡す → 入力不足
- 基本設計書だけの案件で基本設計を変えた → `coverage.py --phase basic_design --strict` を実行、`design_traceability_gate.py` は対象外
- 今回の実行で差し戻し中の行を解消した → 0件ではなく通常の完了条件
- 生成元が `docs/spec/` の外 → 新 HEAD で手順1を通るまで `最終同期:` を書かない

（いずれも文書の規則で、実行テストは無い。最終レビューで本文に規則があることを確かめる）

---

### Task 1: SKILL.md と TEMPLATES.md

**Files:**
- Modify: `skills/tanuki-spec-design/SKILL.md`（起動テンプレートの `実装結果:` 行、手順6a）
- Modify: `TEMPLATES.md`（同じテンプレート行）
- Test: `tests/test_docs_sync.py`（既存。変更しない）

- [ ] **Step 1:** SKILL.md の `実装結果:` 行だけを次に変える。
  `実装結果:                 # 任意（update時）。cc-sdd: kiro-validate-impl の報告と実行時の引数、検証直前・直後の HEAD と git status、tasks.md のパス／cc-sdd なし: 対象機能、検証記録のパス、全テストの結果、完了の根拠、検証直前・直後の HEAD と git status、機能を取り込んだコミット`
- [ ] **Step 2:** `python3 -m unittest discover -s tests -v`。Expected: テンプレート一致テストが `tanuki-spec-design` で FAIL。
- [ ] **Step 3:** TEMPLATES.md の同じ行を同じ文字列にする。
- [ ] **Step 4:** 手順6aを編集する。
  - 6a 冒頭の「cc-sddで機能1つの実装が終わるたび…」の後に「cc-sdd を使わない案件は、下の『記録経路』で入る」を足す
  - 手順1の前に「経路の選び方」（設計書「経路の選び方」3行）
  - 手順1の「既知の限界」の後に「**記録経路**」小見出し：入力・判定1〜4・起点・候補（`[AI検出]`・理由1文）・差し戻しと解消（設計書の同名節）
  - 手順3に「生成物の正本」1〜4
  - 手順6と完了条件に「まだない成果物」3点と「再開と完了の順序」（0件の条件の書き換えを含む）
- [ ] **Step 5:** 同じテストを再実行。Expected: 全件 PASS（PyYAML 不足による既存の失敗を除く。Step 2 と同じ件数で比べる）。
- [ ] **Step 6:** コミット `✨ ⑧にcc-sddを使わない案件の記録経路と生成物・未作成成果物の扱いを追加`

### Task 2: FLOW.md

**Files:**
- Modify: `FLOW.md`（35行目のスイムレーン ⑧、`### ⑧` 節）

- [ ] **Step 1:** スイムレーン ⑧ の「`kiro-validate-impl`の直後に」を「`kiro-validate-impl`の直後（cc-sdd なしの案件は検証記録をコミットした後）に」へ。差し戻し列に「（cc-sdd なしの案件は通常の実装手順）」を足す。
- [ ] **Step 2:** `### ⑧` 節の1文目の後に「cc-sdd を使わない案件は、観点表・テスト結果などの検証記録で入る（記録経路）。」、戻り先に「cc-sdd なしの案件は通常の実装手順へ戻す。」を足す。
- [ ] **Step 3:** `python3 -m unittest discover -s tests -v`。Expected: Task 1 Step 5 と同じ結果。
- [ ] **Step 4:** コミット `📝 FLOWの⑧にcc-sddを使わない案件の入口を追記`
