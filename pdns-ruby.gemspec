# frozen_string_literal: true

require_relative 'lib/pdns_ruby/version'

Gem::Specification.new do |spec|
  spec.name          = 'pdns-ruby'
  spec.version       = PdnsRuby::VERSION
  spec.authors       = ['Vibol Teav']
  spec.email         = ['vibolteav@gmail.com']
  spec.summary       = 'Ruby client for the PowerDNS API'
  spec.description   = 'A simple Ruby client for managing zones and records via the PowerDNS HTTP API. Supports zone CRUD, rrset management, and record operations.'
  spec.homepage      = 'https://github.com/tvcam/pdns-ruby'
  spec.license       = 'MIT'

  spec.required_ruby_version = '>= 2.5'

  spec.files         = Dir['lib/**/*', 'LICENSE', 'README.md', 'CHANGELOG.md']
  spec.require_paths = ['lib']
end
