Rails.application.configure do
  # 当日 .erb や agent クラスを書き換えて、リロードするだけで反映させるための設定。
  # これが無いとテンプレートがキャッシュされ、ライブ編集のデモが成立しない。
  #
  # 注意:config.action_view.cache_template_loading をここで明示すると、
  # Rails 側の "action_view.caching" イニシャライザ(値が nil のときだけ
  # enable_reloading から caching を決める)が働かなくなる。触らないのが正解。
  config.enable_reloading = true
  config.eager_load = false

  config.consider_all_requests_local = true
  config.action_controller.perform_caching = false

  # 当日、実際に送られたリクエストを見せたいときは :debug にする
  config.log_level = ENV.fetch("LOG_LEVEL", "info").to_sym
end
