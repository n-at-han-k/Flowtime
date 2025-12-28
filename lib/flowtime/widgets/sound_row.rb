# frozen_string_literal: true

# SoundRow - Tone selection preference row
#
# Copyright 2021-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class SoundRow < Adw::ActionRow
      type_register

      attr_accessor :tone_key
      attr_reader :check_button

      def initialize(tone_key)
        super()

        @tone_key = tone_key
        @settings = Services::Settings.instance
        @player = Services::TonePlayer.instance

        self.title = @player.get_tone_name(tone_key) || tone_key

        @check_button = Gtk::CheckButton.new
        add_prefix(@check_button)
        self.activatable_widget = @check_button

        signal_connect('activated') { play_sound }
      end

      private

      def play_sound
        @settings.tone = @tone_key
        @player.play_tone(@tone_key)
      end
    end
  end
end
