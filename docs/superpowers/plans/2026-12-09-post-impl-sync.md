# ⑧ 実装後の書き戻し Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 実装後に、cc-sdd の実装結果を `docs/spec/` の正本へ書き戻す工程 ⑧ を tanuki-spec に追加する。

**Architecture:** 新スキルは作らない。`tanuki-spec-design` の `update` モードに任意入力「実装結果」と手順を足し、FLOW.md に ⑧ の行と節を足す。

**Tech Stack:** Markdown のみ。検証は既存の `tests/test_docs_sync.py`（unittest）。

**Spec:** `docs/superpowers/specs/2026-12-09-post-impl-sync-design.md`

## Global Constraints

- 実行タイミングは「機能1つの実装が終わるたび（`kiro-validate-impl` の直後）」。
- 裁定表の各行は KEIGO（ユーザー）が「仕様を直す／コードを直す／仕様に追記」の三択から選ぶ。AIは推奨だけ書く。仕様をコードに無条件で合わせない。
- 覆った決定は `## 決定ログ`（`reports/01_差分・未決事項.md` 内）で旧決定に `Superseded by D-<新>` を付け、新しい決定を `D-<新>` として追記する。却下案も理由付きで残す。
- 手順と完了条件の正本は SKILL.md の手順 6a。FLOW.md は起動条件・担当・戻り先と 6a へのリンクだけ。
- 記録と検出は cc-sdd（Implementation Notes／`kiro-validate-impl`）の役目。⑧ で再実装しない。
- 起動テンプレートは `SKILL.md` と `TEMPLATES.md` で完全一致させる。
- 文章は日本語、一文一動作。

## Review Focus

1. 手順1の5分岐（入力不足→別の実装→実装未完了→完走の証拠不足→有効）が設計書の順に判定され、重複なく1つに決まるか。食い違い以外の理由を含む NO-GO は cc-sdd へ戻るか。
2. 有効な報告で0件（「解消」以外の行なし）→ 裁定表を書かず `最終同期:` 行だけを追記し、ゲート再実行なしで完了になるか。次回の差分の起点がこの行から取れるか。
3. 「コードを直す」 → 正本を変えずに差し戻し、再開時は同じ裁定表・同じIDで状態を引き継ぎ、再実行した報告から食い違いが消えて「解消」になるか。再発したら同じIDで「差し戻し中」に戻るか。ゲート失敗時は「ゲート待ち」のまま残り、再開時に0件扱いにならず、新しい報告なしで、手順1.2だけ確かめてゲート再実行から再開できるか。裁定待ち・差し戻し中は未完了か。
4. 要件定義書に及ぶ食い違い → generator で要件を更新・承認してから下流へ反映する順か。
5. 実装結果の入力欄が `new` モードで渡された → 使わずに update を案内するか。

---

### Task 1: tanuki-spec-design に実装結果の入力と手順を追加

**Files:**
- Modify: `skills/tanuki-spec-design/SKILL.md`（起動テンプレート 14-24行、手順 6 の直後）
- Modify: `TEMPLATES.md`（`## tanuki-spec-design` のコードブロック）
- Test: `tests/test_docs_sync.py`（既存。変更しない）

**Interfaces:**
- Produces: 起動テンプレートの新しい行（両ファイル同一）
  `実装結果:                 # 任意（update時）。kiro-validate-impl の報告と実行時の引数、検証直前・直後の HEAD と git status、tasks.md（Implementation Notes を含む）のパス`
  （`前回の設計成果物:` 行の直後に置く）

- [ ] **Step 1:** `SKILL.md` の起動テンプレートだけに上の行を足す。
- [ ] **Step 2:** `python3 -m unittest discover -s tests -v` を実行。Expected: `test_startup_template_matches_between_skill_md_and_templates_md` が `tanuki-spec-design` で FAIL。
- [ ] **Step 3:** `TEMPLATES.md` の同じ位置へ同じ行を足す。
- [ ] **Step 4:** `SKILL.md` の手順 6 の直後に「6a. 実装後の書き戻し（FLOW ⑧）」を追加する。中身は設計書「⑧ の手順」1〜6 と「完了条件」をそのまま満たす文（Review Focus 1〜5）。`## 出力` の `reports/01_差分・未決事項.md` の説明に「裁定表と `## 決定ログ`（⑧のとき）」を足す。
- [ ] **Step 5:** 同じテストを再実行。Expected: 全件 PASS。
- [ ] **Step 6:** Commit `📝 設計スキルのupdateに実装結果の書き戻し手順を追加`

### Task 2: FLOW.md に ⑧ を追加

**Files:**
- Modify: `FLOW.md`（全体像の1行、スイムレーン表の ⑦ 行の直後、`### ⑦` 節の直後）

**Interfaces:**
- Consumes: Task 1 の手順名「6a. 実装後の書き戻し（FLOW ⑧）」

- [ ] **Step 1:** 全体像の1行の末尾に「→ 実装結果を正本へ書き戻す」を足す。
- [ ] **Step 2:** スイムレーンに ⑧ 行を足す。ユーザ＝裁定表の各行を裁定する。Claude＝`tanuki-spec-design`（update・実装結果あり）の手順 6a を実行する。Codex＝「コードを直す」の行を cc-sdd タスクとして実装する。選択肢・記録・ゲートは書かず 6a へリンクする。
- [ ] **Step 3:** `### ⑧ 実装後の書き戻し` 節を足す。中身は起動条件（機能1つの実装後、`kiro-validate-impl` の直後）・担当・戻り先（コード修正は cc-sdd、要件変更は generator）と、6a へのリンクだけ。手順・完了条件・ゲートのコマンドは書かない。
- [ ] **Step 4:** `python3 -m unittest discover -s tests -v` を実行。Expected: 全件 PASS。全体像の1行に「実装結果を正本へ書き戻す」、スイムレーンに ⑧ の行、`### ⑧` 見出しがそれぞれあることを目視で確認する。
- [ ] **Step 5:** Commit `📝 FLOWに実装後の書き戻し(⑧)を追加`

### Task 3: 既存案件での試行（KEIGOの承認後のみ）

**Files:** 試行先リポジトリの `docs/spec/`（承認された項目だけ）

- [ ] **Step 1:** KEIGO に試行先（soil-groove か kaigo の実装済み機能1つ）を選んでもらう。承認がなければこのタスクは実行しない。コード修正を伴う場合は、その修正も別に承認を得る。
- [ ] **Step 2:** まず検証直前・直後の HEAD と git status を渡さずに 6a の手順1を実行し、「入力不足」で止まることを確かめる。次にすべて渡して手順1〜2を行い、裁定表（0件なら作らない）を差分の該当箇所と一緒に KEIGO に提示する。差分に該当箇所がない候補は「該当差分なし」と書かれ、報告または Implementation Notes の該当箇所が添えられていることも確かめる（そうした候補が出なければ「未確認」と記録）。この時点で `docs/spec/` の正本（reports 以外）が変わっていないことを `git status` で確認する。
- [ ] **Step 3:** KEIGO の選択に従って手順3〜6を行う。合格条件: 選んだ項目だけ仕様が更新される／「コードを直す」は正本を変えずに差し戻され、修正後の再検証で同じIDが「解消」になるまで追える／入力不足と0件が区別される／変更した成果物のゲートが通過する。起きなかったケースは「未確認」と記録する。
- [ ] **Step 4:** 試行で分かった手順の不備を 6a に反映し、Commit `📝 ⑧の試行結果を手順に反映`
