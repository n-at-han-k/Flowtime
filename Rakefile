# frozen_string_literal: true

require 'rake'

desc 'Run the application'
task :run do
  ruby 'bin/flowtime'
end

desc 'Install dependencies'
task :install do
  sh 'bundle install'
end

desc 'Run RuboCop linter'
task :lint do
  sh 'bundle exec rubocop lib bin'
end

desc 'Run RuboCop with auto-correct'
task :lint_fix do
  sh 'bundle exec rubocop -A lib bin'
end

desc 'Show help'
task :help do
  puts <<~HELP
    Flowtime - Ruby GTK4 Application

    Available tasks:
      rake run       - Run the application
      rake install   - Install dependencies
      rake lint      - Run RuboCop linter
      rake lint_fix  - Run RuboCop with auto-correct
      rake help      - Show this help message

    Quick start:
      1. bundle install
      2. rake run

    Requirements:
      - Ruby 3.0+
      - GTK4 development libraries
      - libadwaita development libraries
  HELP
end

task default: :help
