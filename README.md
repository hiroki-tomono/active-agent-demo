# active-agent-demo

[Active Agent](https://github.com/activeagents/activeagent) を **API キーなし・ローカル完結**で試すための土台となる最小 Rails アプリ。
LLM は Docker 上の [Ollama](https://ollama.com/) を使い、外部にリクエストは出ない。

この main ブランチは **Active Agent 導入前**の状態。導入済みの完成形は [`demo` ブランチ](../../tree/demo)にある。

```
ブラウザ ──▶ Rails 8 ──▶ (ここに Active Agent を導入する) ──▶ Ollama(OpenAI 互換 API)──▶ llama3.2:1b
 :3080      app コンテナ                                        ollama コンテナ :11434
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

## モデルを変える

```bash
OLLAMA_MODEL=llama3.2 docker compose up --build      # 3B(約 2GB)
OLLAMA_MODEL=qwen2.5:0.5b docker compose up --build  # さらに軽量(約 400MB)
```

## ここから Active Agent を導入する

```bash
bundle add activeagent
bundle add openai              # provider gem。anthropic / ollama / ruby_llm も選べる
rails generate active_agent:install
rails generate active_agent:agent SummaryAgent summarize
```

導入後の設定(`config/active_agent.yml` の Ollama 向け設定など)や、
実際に組んだときの落とし穴は `demo` ブランチの README を参照。

## 検証済みの組み合わせ

- Rails 8 系 / Ruby 3.3(コンテナ内)
- ollama/ollama:latest + `llama3.2:1b`(既定)
- Docker 27.4.0 / Docker Compose v2.31.0、Apple Silicon(arm64)
