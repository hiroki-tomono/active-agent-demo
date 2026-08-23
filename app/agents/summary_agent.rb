# デモ2:action + プロンプトビュー
#
# action は「公開メソッド + prompt」。prompt が
# app/views/agents/summary/summarize.text.erb をレンダリングして LLM に送る。
class SummaryAgent < ApplicationAgent
  def summarize
    @text = params[:text]
    prompt
  end
end
