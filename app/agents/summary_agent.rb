class SummaryAgent < ApplicationAgent
  def summarize
    # NOTE: promptに引数を渡すと、対応するビューのテンプレートを使わずに引数がそのまま使われる
    prompt(params[:message])
  end
end
