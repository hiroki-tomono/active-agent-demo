class SummaryAgent < ApplicationAgent
  def summarize
    prompt(params[:message])
  end
end
