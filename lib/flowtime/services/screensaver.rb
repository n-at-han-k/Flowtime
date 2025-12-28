# frozen_string_literal: true

# Screensaver - Screensaver integration via D-Bus
#
# Copyright 2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Services
    class ScreensaverError < StandardError; end

    class Screensaver
      # Screensaver interface types
      module Interface
        FREEDESKTOP = :freedesktop
        GNOME = :gnome
        NONE = :none
      end

      BUS_NAME = 'org.freedesktop.ScreenSaver'
      OBJECT_PATH = '/org/freedesktop/ScreenSaver'
      SET_METHOD_NAME = 'SetActive'
      GET_METHOD_NAME = 'GetActive'

      GNOME_BUS_NAME = 'org.gnome.ScreenSaver'
      GNOME_OBJECT_PATH = '/org/gnome/ScreenSaver'

      attr_reader :timer, :supported

      def initialize(timer)
        @timer = timer
        @interface = Interface::NONE
        @connection = nil

        setup_connection
        timer.on_mode_changed { timer_mode_changed }
      end

      def supported?
        @interface != Interface::NONE
      end

      def activate_screensaver
        return unless supported?

        case @interface
        when Interface::FREEDESKTOP
          activate_freedesktop
        when Interface::GNOME
          activate_gnome
        end
      end

      private

      def setup_connection
        @connection = Gio::DBusConnection.get_sync(:session, nil)
        check_screensaver_support
      rescue StandardError => e
        warn "Failed to setup D-Bus connection: #{e.message}"
        @interface = Interface::NONE
      end

      def check_screensaver_support
        # Try freedesktop interface first
        begin
          @connection.call_sync(
            BUS_NAME, OBJECT_PATH,
            BUS_NAME, GET_METHOD_NAME,
            nil, nil, :none, -1, nil
          )
          @interface = Interface::FREEDESKTOP
          return
        rescue StandardError => e
          warn "#{BUS_NAME}.#{GET_METHOD_NAME} unsupported: #{e.message}. Trying fallback..."
        end

        # Try GNOME interface as fallback
        begin
          @connection.call_sync(
            GNOME_BUS_NAME, GNOME_OBJECT_PATH,
            GNOME_BUS_NAME, GET_METHOD_NAME,
            nil, nil, :none, -1, nil
          )
          @interface = Interface::GNOME
        rescue StandardError => e
          warn "Screensaver is not supported on this system: #{e.message}"
          @interface = Interface::NONE
        end
      end

      def timer_mode_changed
        settings = Settings.instance
        screensaver_enabled = settings.activate_screensaver && settings.autostart

        activate_screensaver if @timer.mode == TimerMode::BREAK && screensaver_enabled && supported?
      end

      def activate_freedesktop
        params = GLib::Variant.new('(b)', [true])
        @connection.call_sync(
          BUS_NAME, OBJECT_PATH,
          BUS_NAME, SET_METHOD_NAME,
          params, nil, :none, -1, nil
        )
      rescue StandardError => e
        warn "Failed to activate freedesktop screensaver: #{e.message}"
      end

      def activate_gnome
        params = GLib::Variant.new('(b)', [true])
        @connection.call_sync(
          GNOME_BUS_NAME, GNOME_OBJECT_PATH,
          GNOME_BUS_NAME, SET_METHOD_NAME,
          params, nil, :none, -1, nil
        )
      rescue StandardError => e
        warn "Failed to activate GNOME screensaver: #{e.message}"
      end
    end
  end
end
