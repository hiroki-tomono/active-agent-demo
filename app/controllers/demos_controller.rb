class DemosController < ApplicationController
  # プロンプトのビューを書き換えてリロードするだけで挙動を変えられるようにする。
  # Active Agent は ActiveAgent::Base.view_paths のリゾルバにテンプレートを
  # キャッシュするため、development ではリクエストごとに捨てる。
  before_action :clear_prompt_view_cache, if: -> { Rails.env.development? }

  DEFAULT_TEXT = <<~TEXT.strip
    Rails は関心事ごとに置き場所を与えてきたフレームワークで、メール送信には Mailer、
    非同期処理には Job、WebSocket には Channel が用意されている。
    しかし LLM を呼ぶコードの置き場所は長らく空白で、多くのアプリでは
    認証情報・プロンプト文字列・リトライ・レスポンスのパースが 1 つのクラスに同居していた。
  TEXT

  DEFAULT_INQUIRY = "先月分の請求書がダウンロードできません。至急確認してください。"

  def index
    render :index
  end

  # デモ1:ビューなし。prompt に直接メッセージを渡す
  def plain
    message = params[:message].presence || "こんにちは。あなたは何ですか?一文で答えてください。"

    @result = measure do
      ApplicationAgent.prompt(message: message).generate_now.message.content
    end

    @sent = message
    render :index
  end

  # デモ2:action + ERB プロンプトビュー
  def summarize
    text = params[:text].presence || DEFAULT_TEXT

    @result = measure do
      SummaryAgent.with(text: text).summarize.generate_now.message.content
    end

    @sent = rendered_prompt("summary", "summarize", text: text)
    render :index
  end

  # デモ3:Structured Output(JSON Schema で出力を縛る)
  def classify
    text = params[:text].presence || DEFAULT_INQUIRY

    @result = measure do
      response = ClassifierAgent.with(text: text).classify.generate_now
      JSON.pretty_generate(response.message.parsed_json(symbolize_names: true))
    end

    @sent = rendered_prompt("classifier", "classify", text: text)
    render :index
  end

  private

  # 実際に LLM へ送られたプロンプトを画面に出すために、同じビューをここでも描画する。
  # Active Agent は instructions(システム側)と action のビュー(ユーザー側)を
  # 別のテンプレートとして描画するので、両方を並べて見せる。
  def rendered_prompt(agent_dir, action, assigns)
    instructions = render_view("agents/#{agent_dir}/instructions", assigns)
    message      = render_view("agents/#{agent_dir}/#{action}", assigns)

    "[instructions.text.erb]\n#{instructions}\n\n[#{action}.text.erb]\n#{message}"
  end

  def render_view(template, assigns)
    ApplicationController.render(
      template: template,
      formats: [ :text ],
      assigns: assigns,
      layout: false
    )
  rescue => e
    "(再描画に失敗: #{e.class}: #{e.message})"
  end

  def clear_prompt_view_cache
    ActiveAgent::Base.view_paths.each(&:clear_cache)
    ActionView::LookupContext::DetailsKey.clear
  end

  def measure
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    body = yield
    { body: body, seconds: (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round(2) }
  rescue => e
    { error: "#{e.class}: #{e.message}" }
  end
end
