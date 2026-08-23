# プロンプトのビューを、再起動なしで書き換えられるようにする。
#
# Rails の "action_view.caching" イニシャライザは
# config.action_view.cache_template_loading が nil のときだけ
# enable_reloading からテンプレートキャッシュの有無を決める。
# この最小構成アプリではその配線が効かなかったため、development では明示的に切る。
# (当日 .erb を書き換えてリロードするデモのために必要)
if Rails.env.development?
  Rails.application.config.after_initialize do
    ActionView::Resolver.caching = false
    ActionView::LookupContext::DetailsKey.clear
  end
end
