# frozen_string_literal: true

# PreferencesWindow - Application preferences dialog
#
# Copyright 2021-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class PreferencesWindow < Adw::PreferencesDialog
      type_register

      attr_reader :screensaver

      def initialize(parent, screensaver)
        super()

        @screensaver = screensaver
        @settings = Services::Settings.instance

        self.title = Flowtime._('Preferences')

        setup_ui
        bind_settings
        present(parent)
      end

      private

      def setup_ui
        # Timer preferences page
        @timer_page = Adw::PreferencesPage.new
        @timer_page.title = Flowtime._('Timer')
        @timer_page.icon_name = 'preferences-system-time-symbolic'

        # Timer group
        @timer_group = Adw::PreferencesGroup.new
        @timer_group.title = Flowtime._('Timer Settings')

        # Autostart row
        @autostart_row = Adw::SwitchRow.new
        @autostart_row.title = Flowtime._('Autostart')
        @autostart_row.subtitle = Flowtime._('Automatically start timer after switching modes')
        @timer_group.add(@autostart_row)

        # Break percentage row
        @percentage_row = Adw::SpinRow.new_with_range(10, 100, 5)
        @percentage_row.title = Flowtime._('Break Percentage')
        @percentage_row.subtitle = Flowtime._('Break time as percentage of work time')
        @timer_group.add(@percentage_row)

        # Screensaver row
        @screensaver_row = Adw::SwitchRow.new
        @screensaver_row.title = Flowtime._('Activate Screensaver')
        @screensaver_row.subtitle = Flowtime._('Turn on screensaver during breaks')
        @screensaver_row.visible = @screensaver&.supported? || false
        @timer_group.add(@screensaver_row)

        @timer_page.add(@timer_group)

        # Data group
        @data_group = Adw::PreferencesGroup.new
        @data_group.title = Flowtime._('Data')

        # Months saved row
        @months_row = Adw::SpinRow.new_with_range(1, 6, 1)
        @months_row.title = Flowtime._('Months to Keep')
        @months_row.subtitle = Flowtime._('Number of months of statistics to retain')
        @data_group.add(@months_row)

        @timer_page.add(@data_group)
        add(@timer_page)

        # Sounds page
        @sounds_page = Adw::PreferencesPage.new
        @sounds_page.title = Flowtime._('Sounds')
        @sounds_page.icon_name = 'audio-speakers-symbolic'

        @sounds_group = Adw::PreferencesGroup.new
        @sounds_group.title = Flowtime._('Alert Tone')
        @sounds_group.description = Flowtime._('Sound played when break is over')

        setup_sound_rows
        @sounds_page.add(@sounds_group)
        add(@sounds_page)
      end

      def setup_sound_rows
        tone_player = Services::TonePlayer.instance
        button_group = nil

        tone_player.get_tone_keys.each do |key|
          row = SoundRow.new(key)

          if button_group.nil?
            button_group = row.check_button
          else
            row.check_button.group = button_group
          end

          row.check_button.active = true if key == @settings.tone

          @sounds_group.add(row)
        end
      end

      def bind_settings
        # Bind autostart
        @autostart_row.active = @settings.autostart
        @autostart_row.signal_connect('notify::active') do
          @settings.autostart = @autostart_row.active?
        end

        # Bind break percentage
        @percentage_row.value = @settings.break_percentage
        @percentage_row.signal_connect('notify::value') do
          @settings.break_percentage = @percentage_row.value
        end

        # Bind months saved
        @months_row.value = @settings.months_saved
        @months_row.signal_connect('notify::value') do
          @settings.months_saved = @months_row.value.to_i
        end

        # Bind screensaver
        @screensaver_row.active = @settings.activate_screensaver
        @screensaver_row.signal_connect('notify::active') do
          @settings.activate_screensaver = @screensaver_row.active?
        end
      end
    end
  end
end
