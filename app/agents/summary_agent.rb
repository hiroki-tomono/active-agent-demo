class SummaryAgent < ApplicationAgent
  FETCH_ARTICLE_TOOL = {
    name: "fetch_article",
    description: "記事 ID から本文を取得する",
    parameters: {
      type: "object",
      properties: {
        id: { type: "integer", description: "記事の ID" }
      },
      required: [ "id" ]
    }
  }

  def summarize
    @text = params[:text]
    prompt(response_format: { type: :json_schema, json_schema: "summary_schema" })
  end

  def summarize_article
    prompt(
      message: "記事 #{params[:article_id]} を 30 字以内で要約してください",
      tools: [ FETCH_ARTICLE_TOOL ]
    )
  end

  # LLM が fetch_article を呼ぶと、同名のこのメソッドにルーティングされる
  def fetch_article(id:)
    Article.find(id).body
  end
end
