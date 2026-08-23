# 全 agent の親。ApplicationController / ApplicationMailer と同じ立ち位置。
class ApplicationAgent < ActiveAgent::Base
  # どのプロバイダで生成するかを 1 行で宣言する。
  # モデル名は config/active_agent.yml 側に書いてある。
  generate_with :ollama
end
