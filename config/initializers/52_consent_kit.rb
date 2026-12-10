# frozen_string_literal: true

ConsentKit.configure do |c|
  c.policy_version      = ExampleConfig.consent.policy_version.to_s
  c.signing_key         = ExampleConfig.consent.signing_key
  c.ip_hash_salt        = ExampleConfig.consent.ip_hash_salt
  c.consent_cookie_name = '_example.consent'

  # App owns CSP (45_security.rb)
  c.emit_csp = false

  # Both bundled views are overridden with daisyUI markup and the layout
  # ships no gem stylesheet, so don't serve it either
  c.serve_bundled_assets = false

  c.privacy_policy_path = '/legal/privacy'

  c.logger = Example.logger

  # c.gated_bundles = {
  #   analytics: %i[ga_widgets admin_analytics],
  #   marketing: [:fb_pixel]
  # }
end

class Example
  plugin :consent_kit
end
