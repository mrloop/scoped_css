# frozen_string_literal: true

require_relative 'lib/version'

Gem::Specification.new do |s|
  s.name        = 'scoped_css'
  s.version     = ScopedCss::VERSION
  s.required_ruby_version = '>= 2.7.0'
  s.summary     = 'Scope CSS to templates and ViewComponents'
  # rubocop:disable Layout/LineLength -- good length for description
  s.description = 'scoped_css provides automatic CSS scoping for Rails templates and ViewComponents. It ensures styles are isolated to specific components or templates, preventing CSS conflicts and enabling modular styling. The gem works by automatically adding unique scope identifiers to CSS rules and corresponding HTML elements, making it easy to maintain clean, conflict-free stylesheets in large applications. No CSS preprocessors or postprocessors are required.'
  # rubocop:enable Layout/LineLength
  s.authors     = ['Ewan McDougall']
  s.email       = 'ewan@mrloop.com'
  s.files       = Dir['{lib}/**/*.rb', 'bin/*', 'LICENSE', '*.md']
  s.license     = 'MIT'
  s.require_path = 'lib'
  s.homepage = 'https://github.com/mrloop/scoped_css'

  s.metadata['rubygems_mfa_required'] = 'true'
end
