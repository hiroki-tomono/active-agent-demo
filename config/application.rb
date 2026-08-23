require_relative "boot"

require "rails"
require "active_model/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "active_job/railtie"

module Demo
  class Application < Rails::Application
    config.load_defaults 8.0

    # デモ用の最小構成(DB なし・アセットなし)
    config.eager_load = false
    config.secret_key_base = "active-agent-demo-secret-key-base-for-local-only"
    config.consider_all_requests_local = true
    config.hosts.clear
    config.active_job.queue_adapter = :async

    config.logger = ActiveSupport::Logger.new($stdout)
    config.log_level = :info
  end
end
