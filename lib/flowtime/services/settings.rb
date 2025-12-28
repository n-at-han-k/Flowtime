# frozen_string_literal: true

# Settings - User preferences management
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Services
    class Settings
      DEFAULTS = {
        tone: 'beep.ogg',
        autostart: false,
        distraction_free: false,
        months_saved: 3,
        break_percentage: 25.0,
        activate_screensaver: false
      }.freeze

      attr_reader :tone, :autostart, :distraction_free, :months_saved, :break_percentage, :activate_screensaver

      @@instance = nil

      def self.instance
        @@instance ||= new
      end

      def initialize
        if @@instance
          return @@instance
        end

        @@instance = self
        @gsettings = nil
        @pending_changes = {}

        begin
          @gsettings = Gio::Settings.new(Flowtime::APP_ID)
          load_from_gsettings
        rescue StandardError => e
          warn "Failed to load GSettings: #{e.message}. Using defaults."
          load_defaults
        end

        port_divisor
      end

      def tone=(value)
        @tone = value
        @pending_changes[:tone] = value
      end

      def autostart=(value)
        @autostart = value
        @pending_changes[:autostart] = value
      end

      def distraction_free=(value)
        @distraction_free = value
        @pending_changes[:distraction_free] = value
      end

      def months_saved=(value)
        if value > 6 || value < 0
          warn 'Value for months saved is out of range'
          return
        end
        @months_saved = value
        @pending_changes[:months_saved] = value
      end

      def break_percentage=(value)
        if value < 10 || value > 100
          warn 'Break percentage is out of bounds'
          return
        end
        @break_percentage = value
        @pending_changes[:break_percentage] = value
      end

      def activate_screensaver=(value)
        @activate_screensaver = value
        @pending_changes[:activate_screensaver] = value
      end

      def save
        return unless @gsettings

        @pending_changes.each do |key, value|
          gsettings_key = key.to_s.tr('_', '-')
          case value
          when String
            @gsettings.set_string(gsettings_key, value)
          when Integer
            @gsettings.set_int(gsettings_key, value)
          when Float
            @gsettings.set_double(gsettings_key, value)
          when TrueClass, FalseClass
            @gsettings.set_boolean(gsettings_key, value)
          end
        end
        @gsettings.apply
        @pending_changes.clear
      rescue StandardError => e
        warn "Failed to save settings: #{e.message}"
      end

      private

      def load_from_gsettings
        @tone = @gsettings.get_string('tone')
        @autostart = @gsettings.get_boolean('autostart')
        @distraction_free = @gsettings.get_boolean('distraction-free')
        @months_saved = @gsettings.get_int('months-saved')
        @break_percentage = @gsettings.get_double('break-percentage')
        @activate_screensaver = @gsettings.get_boolean('activate-screensaver')
      rescue StandardError
        load_defaults
      end

      def load_defaults
        @tone = DEFAULTS[:tone]
        @autostart = DEFAULTS[:autostart]
        @distraction_free = DEFAULTS[:distraction_free]
        @months_saved = DEFAULTS[:months_saved]
        @break_percentage = DEFAULTS[:break_percentage]
        @activate_screensaver = DEFAULTS[:activate_screensaver]
      end

      def port_divisor
        return unless @gsettings

        begin
          divisor = @gsettings.get_int('break-divisor')
          return if divisor < 0

          @gsettings.set_double('break-percentage', 100.0 / divisor)
          @gsettings.set_int('break-divisor', -1)
          @break_percentage = 100.0 / divisor
        rescue StandardError
          # Key doesn't exist, ignore
        end
      end
    end
  end
end
