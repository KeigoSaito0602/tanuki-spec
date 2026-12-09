---
name: tanuki-spec-design
description: 未完成でもよい要件定義書を入力に、既存コード調査・確認質問・要件から設計へのトレーサビリティを伴う基本設計書と詳細設計書を生成・差分追従更新する。要件定義書から設計を起こす、設計変更を追従する、brownfield案件を設計するときに使う。
---

# tanuki-spec-design

> 🚀 **30秒でわかる**: 要件定義書を渡すと、それをどう作るかを描いた設計書に起こし、後から要件が変わっても追いかけて直してくれる。

> 📖 わからない用語は [用語集（GLOSSARY.md）](../../GLOSSARY.md) を参照。

要件定義書だけでなく、既存プロジェクトと調査記録を読み、リスクに応じた基本設計書・詳細設計書と設計トレーサビリティを作る設計特化フロー。既存`tanuki-spec-generator`の設計工程は置き換えず、併用する。テンプレートは構造のガイドであり、全項目を均等に埋めることを目的にしない。

## 起動テンプレート

```text
tanuki-spec-design
要件定義書:              # 必須。未完成でも可
対象func:                # phase内の機能名（例: 予約）。出力先 <phase>/func-<名前>/ の <名前> になる
既存コード:               # 任意。リポジトリまたは対象パス
要件トレーサビリティ:      # traceability.yaml。なければ作成を提案
モード:                   # new（既定）/ update
前回の設計成果物:          # updateでは必須
実装結果:                 # 任意（update時）。kiro-validate-impl の報告と実行時の引数、検証直前・直後の HEAD と git status、tasks.md（Implementation Notes を含む）のパス
```

入力を受け取ったら、設計開始前にまず読み取り専用でcc-sddの導入状態を確認する。

```bash
python3 evaluation/cc_sdd_preflight.py <project-root> --agent <codex|claude> --check
```

`missing`の場合は、固定版`cc-sdd@3.0.2`と、追加先（Codexは`.agents/skills/`、Claudeは`.claude/skills/`、共通は`.kiro/settings/`）をユーザーへ提示する。**ユーザーがこの導入へ明示的に同意した後だけ**、同じコマンドの`--check`を`--ensure --consent`へ変えて実行する。`--agent`は省略しない。`partial`または`legacy`の場合は`--ensure`を実行せず、既存状態と手動移行が必要な理由を報告する。

cc-sddはDiscovery、責任境界、実装運用（`.kiro/`）を担う。tanuki-specの正本はプロジェクトの`docs/spec/`であり、cc-sddの`requirements.md`・`design.md`は参照カードまたは自動生成要約に限る。詳しい同期規則、調査の深さ、読者向け再編集は[`references/cc-sdd-integration.md`](./references/cc-sdd-integration.md)と[`references/spec-quality-principles.md`](./references/spec-quality-principles.md)を読む。

## 手順

0. 入力として渡された`<phase>`から`docs/spec/system-baseline/`を解決する
   （カレントディレクトリ基準ではなく、`<phase>`の親を辿って解決する）。存在する場合は
   `システム構成・共通基盤.md`・`非機能ベースライン.md`を読み、記載と矛盾しない内容にする。
   共通用語は`GLOSSARY.md`を正とする。存在しない場合はこのステップを省略する
   （初回フェーズ等でまだ作られていないことがある）。
   参照した場合は、`reports/01_差分・未決事項.md`に「参照したベースライン文書」を記録する。

   さらに、プロジェクトルートの規約・目的・利用者、既存の`docs/spec/`、`.kiro/steering/`、対象`.kiro/specs/`の`brief.md`・`roadmap.md`・`research.md`（存在するもの）を読み、既存コード・画面・データ・外部連携の事実を確認する。事実・推測・未確定事項を分け、見つからない資料は推測で補わない。

1. 入力の要件定義書、`spec-items.yaml`、`templates/basic-design-template.md`、`templates/detailed-design-template.md`を読む。テンプレートは構造のガイドとして使い、リスク分類と読者の判断に必要な項目を選ぶ。選んだ項目の記入ガイド・出典・品質観点は、テンプレート末尾の「付録: 項目の根拠一覧」の該当ID行から確認する。要件IDが無い場合は、`traceability-template.yaml`を使い`BR-`、`FR-`、`NFR-`を採番する。
2. 既存コードがある場合、調査担当を分けてリポジトリ構成、実行経路、データ、外部連携、認証、テストを調べる。`research.md`または案件の調査記録には、問い・情報源・確認できた事実・比較した案・採用しなかった理由を残す。調査結果は事実と推測を分け、設計の根拠に使う。
3. 要件にないが設計に必要な決定事項を質問する。例: 利用者と権限、保存期間、外部連携、性能目標、障害時の復旧、移行、運用担当。回答なしは勝手に確定せず`[要確認: 質問]`を残す。
4. 基本設計書・詳細設計書は、先頭を読者向け本文として案件別に編集する。**本文は概要ではなく、監査付録を開かなくても実装判断が完結する一枚設計書**にする。目的・境界・主要シナリオ・方式と判断理由・データ・失敗と復旧・リスク・未決事項から必要な章だけを選び、低リスク部分は表へ畳み、高リスク部分を深掘りする。テンプレートの全FILLブロックと根拠一覧は`## 付録: 監査用項目`以下へ隔離する。付録には`[入力] 要件ID`、`[参照] 既存コード`と本文の見出し・`BD/DD-ID`への参照を置き、本文と同じ設計説明を再掲しない。本文にない設計判断を付録だけへ書いた場合は不合格とする。該当する場合は次を本文へ明記する。
   - 状態変化、外部連携、競合がある処理はシーケンスまたは番号付きフローで示す。
   - データ間の関係はER図とキー・多重度で示す。
   - RDBはDDL、NoSQLはコレクション・主要フィールド・インデックス・セキュリティルールを物理設計として示す。該当しない方式のDDLを捏造しない。
5. `templates/design-traceability-template.yaml`から`design-traceability.yaml`を作る。要件ごとに設計要素を`BD-xxx`（基本設計）または`DD-xxx`（詳細設計）で表し、`requirement_ids`に`BR/FR/NFR`を指定する。既存`traceability.yaml`は変更しない。
6. `new`では成果物を新規作成する。`update`では要件定義書・`traceability.yaml`・前回の設計書・`design-traceability.yaml`を比較し、追加・変更・削除された要件と影響するBD/DDだけを更新する。削除された要件の設計要素は削除せず、まず`[要確認: 廃止してよいか]`として確認する。

   6a. **実装後の書き戻し（FLOW ⑧）**: `update`で`実装結果:`が渡されたときに行う。`new`で渡された場合は使わず、`update`での実行を案内する。cc-sddで機能1つの実装が終わるたび、`kiro-validate-impl`の直後に、実装で分かった事実を`docs/spec/`の正本へ戻す。実装の記録（Implementation Notes）と食い違いの検出（`kiro-validate-impl`）はcc-sddの役目なので、ここでは作り直さない。

      **厳密さの線引き**: 判定を誤ったときの損害は「仕様書がしばらく古いまま残る」ことで、次の⑧で拾い直せる。機械で確かめるのは、取り違えやすい3点（別の実装を見ていないか・実装が終わっているか・差分の起点）だけにする。どの行を仕様に反映するかは必ずユーザーが決める。cc-sddの報告形式で取れない証拠は求めない。

      1. 入力を確かめる。次の順に判定し、最初に当たった分岐で止まる。
         1. 入力不足: `## Validation Report`、検証の実行時の引数、検証の直前と直後に控えた`git rev-parse HEAD`と`git status --porcelain -- . ':!docs/spec'`、tasks.md（Implementation Notesを含む）のどれかが欠ける／報告が出ない／`DECISION`が`MANUAL_VERIFY_REQUIRED`／検証の直前と直後でHEADが違う／`docs/spec/`以外に未コミットの変更があった。何が足りないかを報告して止まる。0件とは扱わない。`docs/spec/`は⑧自身が書き換えるので比較から外す。
         2. 別の実装: ⑧の開始時点で、`git diff --quiet <検証時HEAD> -- . ':!docs/spec'`が失敗する、または`git status --porcelain -- . ':!docs/spec'`が空でない。再検証を依頼して止まる。
         3. 実装未完了: `MECHANICAL_RESULTS`のどれかが`FAIL`、`BLOCKED_TASKS`が空でない、またはtasks.mdに`[x]`でないタスクが残る。cc-sddへ戻し、⑧には入らない。
         4. 完走の証拠不足: 機能名だけを指定して（タスク番号を絞らずに）実行されていない（引数なしの実行も含む）、または`COVERAGE`・`DESIGN`の欄が空。入力不足として止まる。
         5. 有効な報告: 上のどれにも当たらない。`DESIGN`と`COVERAGE`の食い違い（`Architecture drift`、`Dependency direction`の違反、`File Structure Plan vs actual`の不一致、`Coverage gaps`）を候補にする。`NO-GO`のときは、`REMEDIATION`が空でなく、その全項目が候補のどれかに対応し、ほかの欄（`INTEGRATION`・`MECHANICAL_RESULTS`など）に候補外の失敗が書かれていない場合だけ手順2へ進む。それ以外はcc-sddへ戻す。

         差分は渡されたファイルを使わず、`git diff <起点>..<検証時HEAD> -- . ':!docs/spec'`で作る。起点は対象機能の`reports/01_差分・未決事項.md`の最後の`最終同期: <SHA>`行。無ければ`git log --diff-filter=A --format=%H <検証時HEAD> -- .kiro/specs/<機能>/tasks.md`で得たtasks.mdの作成コミット。結果が1件でない、または起点が検証時HEADの祖先でない（`git merge-base --is-ancestor`が失敗）場合は入力不足として止まる。

         既知の限界: 報告には検証したタスクの一覧が載らない。「全タスクを検証した」ことは、tasks.mdの全`[x]`と`BLOCKED_TASKS`が空であることで代用する。

      2. 裁定表を作る。既存の裁定表（`reports/01_差分・未決事項.md`）があれば先に読む。未完了の行（未裁定／ゲート待ち／差し戻し中）も新しい候補もなければ、完了条件の0件へ進む。候補があるときだけ、同じファイルに表を作る・追記する。reportsは正本ではないので、ユーザーの裁定前に書いてよい。再開時もこの表を読む。

         | ID | 仕様の記述 | 実装の事実 | 裁定（仕様を直す／コードを直す／仕様に追記） | 理由 | 状態 |
         |---|---|---|---|---|---|

         食い違いに加え、報告やImplementation Notesにある「既存の記述と矛盾しないが正本に足すべき事実」も載せる。独自の検出は足さない。AIは推奨だけ書き、裁定はユーザーが選ぶ。表は差分の該当箇所と一緒に提示する。差分に該当箇所がない候補（変更していない実装への`Coverage gaps`など）は「該当差分なし」と書き、報告またはImplementation Notesの該当箇所を添える。候補は落とさない。

         各行の状態は、未裁定／ゲート待ち／反映済み／差し戻し中／解消のどれか。行のIDは最後まで変えない。

      3. 「仕様を直す」「仕様に追記」の行だけ、該当するBD/DDを更新し、行を「ゲート待ち」にする。要件定義書に及ぶ場合は、`tanuki-spec-generator`で要件を更新・承認してから設計・テスト文書へ反映する。
      4. 覆った決定は、同じファイルの`## 決定ログ`で旧決定に`Superseded by D-<新>`を付け、新しい決定を`D-<新>`として追記する（理由・日付）。却下した案も理由を付けて残す。行は消さない。
      5. 「コードを直す」の行は、正本を変えずにcc-sddのタスクへ差し戻し、「差し戻し中」にする。修正後に`kiro-validate-impl`を再実行して手順1からやり直し、その行の食い違いが報告から消えたら「解消」にする。新しい食い違いは新しいIDで足す。「反映済み」の行と同じ食い違いが報告に出ても、新しい候補にはしない（cc-sdd側の参照カードが古いだけのことがあるため。既存IDを参照する）。「解消」にした食い違いが後の報告で再び出たら、同じIDを「差し戻し中」に戻す。
      6. 変更した成果物ごとにゲートを再実行する。要件は`traceability_gate.py`、設計は`design_traceability_gate.py`、テスト項目書は`test_traceability_gate.py`。通過した行を「反映済み」にする。失敗した行は「ゲート待ち」のまま残し、⑧は未完了とする。再開時は新しい報告を求めず、前回の`実装結果:`をそのまま渡す。手順1.2（別の実装）だけを確かめ、通ればその行の成果物を直してゲートを再実行する。`docs/spec/`の変更が裁定した行の範囲に収まっているかは、ユーザーが差分を見て確かめる。

      **完了条件**（どちらか）:
      - 有効な報告があり、未完了の行（未裁定／ゲート待ち／差し戻し中）も新しい候補もない。`最終同期: <検証時HEAD> <日付> 0件`を1行だけ追記する。ゲートの再実行は不要。
      - 表の全行が「反映済み」か「解消」で、仕様側の変更に対応するゲートがすべて通過している。決定ログだけを変えた場合は、`Superseded by`の参照先IDが実在することを確かめる。最後に`最終同期: <検証時HEAD> <日付>`を追記する。

      裁定待ち、ゲート待ち、差し戻し中の行がある、ゲートが失敗した、またはゲートを実行できない場合は未完了とする。
7. 以下を実行し、未記入やリンク切れがあれば該当箇所を修正する。

```bash
python3 evaluation/coverage.py <基本設計書.md> --phase basic_design --strict
python3 evaluation/coverage.py <詳細設計書.md> --phase detailed_design --strict
python3 evaluation/design_traceability_gate.py <design-traceability.yaml>
python3 evaluation/render_design_traceability_docs.py <design-traceability.yaml> --output-dir <phase>/func-<名前>/tests
python3 evaluation/render_html_views.py <phase>
python3 evaluation/render_html_views.py <phase> --check
```

HTMLレンダラはフェーズ内に存在する文書だけを生成対象とし、未着手工程はエラーにせずスキップする。`--check` はファイルを書き換えず、生成対象の欠落・正本との差分・不要な旧派生物・未記入の読者向け本文・マーカー不整合だけを表示し、スキップ対象自体は表示しない。HTMLは閲覧用の派生物なので、内容を直す場合は正本Markdown/YAMLを更新して再生成する。

8. レビューは`tanuki-spec-reviewer`へ渡す。設計工程は`--design-traceability`付きでレビュー記録を検証する。
9. 設計書の散文を出力する前に、[`references/cognitive-doc-principles.md`](./references/cognitive-doc-principles.md) の「症状を二つに分ける」「文レベルの規範」「語彙の規範」「想起を組み込む規範」で自己点検する。設計判断は、代替案・根拠・トレードオフ・再検討条件を示して読み手が検証できる形に残す。案件固有の品質判断は[`references/spec-quality-principles.md`](./references/spec-quality-principles.md)に従う。

## 出力

> 置き場所・命名は [`../../docs/spec-directory-standard.md`](../../docs/spec-directory-standard.md) に従う（フェーズ別レイアウト）。

- `<phase>/func-<名前>/02_基本設計書.md`、`<phase>/func-<名前>/03_詳細設計書.md`
- `<phase>/func-<名前>/design-traceability.yaml`（要件とBD/DDの正本）
- `<phase>/func-<名前>/tests/design-traceability.md`（正本から生成する対応表）
- `<phase>/views/02_設計書.html`（全funcの基本・詳細設計を統合し、シーケンス・ER・DDLまたはNoSQL物理設計を確認できる一枚の閲覧用HTML）
- `<phase>/func-<名前>/reports/01_差分・未決事項.md`（要確認事項、既存コード調査結果、update時の影響範囲。⑧のときは裁定表・`## 決定ログ`・`最終同期:`行）

## 共有コア

`spec-items.yaml`、`templates/`、評価スクリプトは`tanuki-spec-all`へのsymlinkを使う。複製や`sys.path`注入をしない。`approval_status`が`pending_owner_approval`の間、成果物はドラフトであり承認状態を変更しない。
