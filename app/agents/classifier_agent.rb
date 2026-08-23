# デモ3:Structured Output
#
# response_format で JSON Schema を要求すると、
# app/views/agents/classifier/inquiry_schema.json のスキーマで出力が縛られる。
#
# 注意:スキーマ名を省略(`response_format: :json_schema`)すると、gem は
# スキーマを action と同じ名前(classify)で探し、classify.text.erb を
# JSON としてパースしようとして落ちる。ここでは名前を明示して衝突を避けている。
class ClassifierAgent < ApplicationAgent
  def classify
    @text = params[:text]
    prompt(response_format: { type: :json_schema, json_schema: "inquiry_schema" })
  end
end
