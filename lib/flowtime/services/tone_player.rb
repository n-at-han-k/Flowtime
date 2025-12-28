# frozen_string_literal: true

# TonePlayer - Audio playback for alert tones
#
# Copyright 2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Services
    class TonePlayer
      Sound = Struct.new(:name, :sound_file)

      TONES = {
        'baum.ogg' => 'Baum',
        'beep.ogg' => 'Beep',
        'tone.ogg' => 'Tone',
        'bleep.ogg' => 'Bleep'
      }.freeze

      attr_reader :tone_map

      @@instance = nil

      def self.instance
        @@instance ||= new
      end

      def initialize
        if @@instance
          return @@instance
        end

        @@instance = self
        @tone_map = {}
        @media_file = nil

        TONES.each do |file, name|
          register_sound(name, file)
        end
      end

      def register_sound(name, sound_file)
        resource_path = "/#{Flowtime::APP_ID.tr('.', '/')}/#{sound_file}"
        @tone_map[sound_file] = Sound.new(name, resource_path)
      end

      def play_tone(key)
        return unless @tone_map.key?(key)

        sound = @tone_map[key]

        begin
          # Stop current playback if any
          @media_file&.pause if @media_file&.playing

          # Create new media file from resource
          file = Gio::File.new_for_uri("resource://#{sound.sound_file}")
          @media_file = Gtk::MediaFile.for_file(file)
          @media_file.play
        rescue StandardError => e
          warn "Failed to play tone: #{e.message}"
        end
      end

      def get_tone_keys
        @tone_map.keys
      end

      def get_tone_name(tone_key)
        @tone_map[tone_key]&.name
      end
    end
  end
end
