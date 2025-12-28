# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = 'flowtime'
  spec.version       = '6.5'
  spec.authors       = ['Diego Iván M.E']
  spec.email         = ['diegoivan.mae@gmail.com']

  spec.summary       = 'A productivity application implementing the Flowtime technique'
  spec.description   = <<~DESC
    Flowtime is a GTK4 desktop application that implements the Flowtime working technique,
    an alternative to Pomodoro that allows you to work in flow states. Break time is
    calculated as a percentage (default 25%) of your work time.
  DESC
  spec.homepage      = 'https://github.com/Diego-Ivan/Flowtime'
  spec.license       = 'GPL-3.0-or-later'

  spec.required_ruby_version = '>= 3.0.0'

  spec.files = Dir.glob('{bin,lib,data}/**/*') + %w[
    Gemfile
    Rakefile
    README.md
    COPYING
    flowtime.gemspec
  ]
  spec.bindir        = 'bin'
  spec.executables   = ['flowtime']
  spec.require_paths = ['lib']

  spec.add_dependency 'adwaita', '~> 0.2'
  spec.add_dependency 'gtk4', '~> 4.2'
  spec.add_dependency 'nokogiri', '~> 1.15'

  spec.add_development_dependency 'rake', '~> 13.0'
  spec.add_development_dependency 'rubocop', '~> 1.50'
end
