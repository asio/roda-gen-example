# frozen_string_literal: true

require 'web-push'

class Example
  # Keys in settings/<env>.local.yml (rake secrets:install), subject in settings.yml
  VAPID_OPTIONS = {
    subject:     ExampleConfig.web_push.subject,
    public_key:  ExampleConfig.web_push.public_key,
    private_key: ExampleConfig.web_push.private_key
  }.freeze
end
