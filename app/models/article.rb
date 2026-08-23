class Article
  include ActiveModel::Model   # DB もテーブルも使わないので ActiveRecord ではなく ActiveModel

  attr_accessor :id, :body

  SAMPLES = {
    1  => "Ruby on Rails は 2004 年に公開されたフルスタックの Web フレームワーク。" \
          "「設定より規約」を掲げ、関心事ごとに置き場所を与える設計思想で知られる。",
    2 => "Active Agent は Rails に AI レイヤーを足す gem。プロンプトを ERB のビューとして扱い、" \
          "Mailer と同じ形で AI 機能を書ける。tool calling や Structured Output も同じ骨格に載る。"
  }.freeze

  def self.find(id)
    new(id: id.to_i, body: SAMPLES.fetch(id.to_i, "該当する記事がありません(id: #{id})"))
  end
end
