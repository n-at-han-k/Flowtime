# frozen_string_literal: true

# Application - Main GTK Application class
#
# Copyright 2021-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  class Application < Adw::Application
    COPYRIGHT = "Copyright \u00A9 2021-2024 Diego Iván M.E"
    DEVELOPERS = ['Diego Iván M.E<diegoivan.mae@gmail.com>'].freeze
    ARTISTS = ['Brage Fuglseth', 'David Lapshin'].freeze
    SOUND_ARTISTS = [
      'Mike Koenig https://soundbible.com/1251-Beep.html',
      'SoundBible https://soundbible.com/1815-A-Tone.html'
    ].freeze

    def initialize
      super(
        application_id: APP_ID,
        flags: :flags_none
      )

      @main_window = nil

      setup_actions
      setup_accels
    end

    def do_activate
      @main_window ||= Widgets::Window.new(self)
      @main_window.present
    end

    def do_shutdown
      settings = Services::Settings.instance
      settings.save
      super
    end

    private

    def setup_actions
      # Quit action
      quit_action = Gio::SimpleAction.new('quit', nil)
      quit_action.signal_connect('activate') { action_close }
      add_action(quit_action)

      # About action
      about_action = Gio::SimpleAction.new('about', nil)
      about_action.signal_connect('activate') { about_flowtime }
      add_action(about_action)

      # Preferences action
      preferences_action = Gio::SimpleAction.new('preferences', nil)
      preferences_action.signal_connect('activate') { flowtime_preferences }
      add_action(preferences_action)
    end

    def setup_accels
      set_accels_for_action('app.quit', ['<Ctrl>Q'])
      set_accels_for_action('app.preferences', ['<Ctrl>comma'])
    end

    def flowtime_preferences
      @main_window&.show_preferences
    end

    def action_close
      return unless @main_window

      @main_window.query_quit do |should_quit|
        quit if should_quit
      end
    end

    def about_flowtime
      about = Adw::AboutDialog.new
      about.application_icon = APP_ID
      about.application_name = 'Flowtime'
      about.artists = ARTISTS
      about.copyright = COPYRIGHT
      about.developers = DEVELOPERS
      about.issue_url = 'https://github.com/Diego-Ivan/Flowtime/issues'
      about.license_type = :gpl_3_0
      about.translator_credits = Flowtime._('translator_credits')
      about.version = VERSION
      about.website = 'https://github.com/Diego-Ivan/Flowtime'

      about.add_credit_section(Flowtime._('Sounds by'), SOUND_ARTISTS)

      about.present(active_window)
    end
  end
end
