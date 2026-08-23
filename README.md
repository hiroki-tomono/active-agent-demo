# active-agent-demo

[Active Agent](https://github.com/activeagents/activeagent) を **API キーなし・ローカル完結**で試すための最小 Rails アプリ。
社内勉強会「Active Agentを知っておく」のデモ用に作ったもの。
LLM は Docker 上の [Ollama](https://ollama.com/) を使い、外部にリクエストは出ない。

```
ブラウザ ──▶ Rails 8 + Active Agent 1.3.1 ──▶ Ollama(OpenAI 互換 API)──▶ llama3.2:1b
 :3080              app コンテナ                    ollama コンテナ :11434
```

## 動かす

```bash
git clone https://github.com/hiroki-tomono/active-agent-demo.git
cd active-agent-demo
docker compose up --build
```

初回は Ruby イメージのビルドとモデル(約 1.3GB)の pull が走る。
`app` は `pull-model` の完了を待ってから起動するので、順番を気にする必要はない。

起動したら <http://localhost:3080> を開く。

```bash
docker compose down          # 停止
docker compose down -v       # ダウンロード済みモデルも消す
```

ホスト側のポートは変更できる(既定 3080 は、手元の Rails 開発サーバ 3000 と衝突させないため)。

```bash
APP_PORT=4000 docker compose up
```

## デモの中身

| デモ | 何を見せるか | 触るファイル |
|---|---|---|
| 1 | ビューなしで 1 往復。まず繋がることの確認 | `app/agents/application_agent.rb` |
| 2 | action + ERB プロンプトビュー。**送られたプロンプトを画面に併記** | `app/agents/summary_agent.rb` / `app/views/agents/summary/{instructions,summarize}.text.erb` |
| 3 | Structured Output。JSON Schema をビューとして置き、`parsed_json` で受け取る | `app/agents/classifier_agent.rb` / `app/views/agents/classifier/{instructions,classify}.text.erb` + `inquiry_schema.json` |

### 当日おすすめの見せ方

1. デモ 2 を 1 回動かして、画面に出る「送られたプロンプト」を見せる
2. **`app/views/agents/summary/instructions.text.erb` をその場で書き換える**
   (「100 字以内で 1 文」→「箇条書き 3 点で」など)
3. リロードするだけで挙動が変わる ← 「プロンプトが View である」ことの体感

再起動は不要(`config.enable_reloading` と、後述のビューキャッシュ破棄で対応済み)。

## 速度の実測(重要)

**Docker Desktop 上の Ollama は Apple GPU を使えないため CPU 実行**になり、かなり遅い。
Apple Silicon(M シリーズ / メモリ 16GB)での実測:

| モデル | 要約 1 回 | 備考 |
|---|---|---|
| `llama3.2:1b`(既定) | 約 40 秒 | 日本語の要約はそれなり。分類はよく外す |
| `llama3.2`(3B) | 約 130 秒 | 品質は上がるが、その場で待たせるには長い |

初回リクエストはモデルのロードでさらに数十秒かかる。**当日は事前に 1 回叩いて温めておくこと。**

### もっと速くしたい場合(ホストの Ollama を使う)

ホストに Ollama を入れて起動すれば Metal(GPU)が使われ、体感は桁違いに速くなる。
Rails だけ Docker に残し、LLM をホスト側に出す構成:

```bash
brew install ollama && ollama serve      # 別ターミナルで
ollama pull llama3.2

# app だけ起動し、ホストの Ollama に向ける
OLLAMA_BASE_URL=http://host.docker.internal:11434/v1 \
OLLAMA_MODEL=llama3.2 \
  docker compose up --build app
```

> この構成は本リポジトリの検証環境(ホストに Ollama 未インストール)では未検証。
> 当日使うなら事前に一度試しておくこと。

## モデルを変える

```bash
OLLAMA_MODEL=llama3.2 docker compose up --build      # 3B(約 2GB)
OLLAMA_MODEL=qwen2.5:0.5b docker compose up --build  # さらに軽量(約 400MB)
```

## 構成のポイントと、はまった点

実際に組んで踏んだ落とし穴。**当日の話のネタとしてそのまま使える。**

### 1. Ollama プロバイダに必要な gem は `openai`

Ollama は OpenAI 互換 API なので、gem 側の実装(`OllamaProvider < OpenAI::ChatProvider`)は
`openai` gem を要求する。`ollama` という gem を入れるのではない。

```ruby
gem "activeagent", "~> 1.3"
gem "openai", "~> 0.34"   # ← これが必要
```

`config/active_agent.yml` は `service: "Ollama"` と `base_url` を書くだけ。
`api_key` は不要(gem 側の既定値 `"ollama"` が入る)。

### 2. スキーマ名を action 名と同じにすると壊れる

`prompt(response_format: :json_schema)` と書くと、gem は **action と同じ名前**の
`.json` テンプレートを探す。ところが解決したテンプレートを再描画するときに
フォーマット指定が落ちるため、`classify.text.erb`(プロンプト本文)が
JSON としてパースされて `JSON::ParserError` になる。

そのため本デモではスキーマ名を明示している:

```ruby
prompt(response_format: { type: :json_schema, json_schema: "inquiry_schema" })
```

ドキュメントにある入れ子(`agents/classifier/classify/schema.json`)も試したが、
`_prefixes` が action 名を含まない状態で確定するため引けなかった(v1.3.1)。

### 3. 最小構成では `active_model/railtie` が必要

gem 内部で `ActiveModel::Model` を使うため、`rails/all` を使わない最小アプリでは
`require "active_model/railtie"` を明示しないと起動時に `NameError` になる。

### 4. プロンプトのビューはキャッシュされる

`ActiveAgent::Base.view_paths` のリゾルバがテンプレートをキャッシュするため、
`.erb` を書き換えても再起動まで反映されない。ライブ編集デモのために、
development ではリクエストごとに捨てている(`DemosController#clear_prompt_view_cache`)。

なお `config.action_view.cache_template_loading` を**明示的に false にすると逆効果**。
Rails の `action_view.caching` イニシャライザは、この値が `nil` のときだけ
`enable_reloading` からキャッシュの有無を決める実装のため(`config/initializers/reloadable_prompt_views.rb` のコメント参照)。

### 5. 小さいモデルは「スキーマは守るが中身は間違える」

デモ 3 は JSON Schema に `enum` を入れているので、`category` / `urgency` は必ず
選択肢の中から返る。しかし `llama3.2:1b` は「領収書の発行方法が分かりません」を
`不具合` に分類したりする。**構造の保証と内容の正しさは別問題**という、
そのまま議論に使える教材になっている。

## 検証済みの組み合わせ

- activeagent 1.3.1 / Rails 8.1.3 / Ruby 3.3(コンテナ内)
- openai gem 0.34 系
- ollama/ollama:latest + `llama3.2:1b`(既定)、`llama3.2` 3B でも動作確認
- Docker 27.4.0 / Docker Compose v2.31.0、Apple Silicon(arm64)
- デモ 1・2・3 すべて `docker compose up` から通しで動作確認済み
