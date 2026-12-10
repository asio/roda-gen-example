# frozen_string_literal: true

# Rodauth's own /account/* routes (login, change-*) never reach this branch, example.rb runs
# r.rodauth before r.hash_branches so only the app's own /account/* pages fall through
class Example
  hash_branch('account') do |r|
    rodauth.require_authentication
    r.hash_branches('account')
  end
end
