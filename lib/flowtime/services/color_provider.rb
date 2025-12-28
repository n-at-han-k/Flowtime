# frozen_string_literal: true

# ColorProvider - UI theming based on timer mode
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Services
    class ColorProvider
      WORK_ACCENT_HEX = '#1c71d8'
      BREAK_ACCENT_HEX = '#8ff0a4'

      attr_reader :mode, :current_provider

      @@instance = nil

      def self.instance
        @@instance ||= new
      end

      def initialize
        if @@instance
          return @@instance
        end

        @@instance = self
        @mode = TimerMode::WORK
        @break_provider = Gtk::CssProvider.new
        @current_provider = nil

        setup_style_manager
      end

      def mode=(value)
        @mode = value

        if @mode == TimerMode::WORK
          disable_break_colors
        else
          enable_break_colors
        end
      end

      def work_accent
        color = Gdk::RGBA.new
        color.parse(WORK_ACCENT_HEX)
        color
      end

      def break_accent
        color = Gdk::RGBA.new
        color.parse(BREAK_ACCENT_HEX)
        color
      end

      private

      def setup_style_manager
        style_manager = Adw::StyleManager.default
        style_manager.signal_connect('notify::dark') { on_style_changed }
        on_style_changed
      rescue StandardError => e
        warn "Failed to setup style manager: #{e.message}"
      end

      def enable_break_colors
        @current_provider = @break_provider
        display = Gdk::Display.default
        Gtk::StyleContext.add_provider_for_display(
          display,
          @current_provider,
          Gtk::STYLE_PROVIDER_PRIORITY_APPLICATION
        )
      end

      def disable_break_colors
        return unless @current_provider

        display = Gdk::Display.default
        Gtk::StyleContext.remove_provider_for_display(display, @current_provider)
        @current_provider = nil
      end

      def on_style_changed
        if Adw::StyleManager.default.dark?
          load_break_dark
        else
          load_break_light
        end
      end

      def load_break_dark
        @break_provider.load_from_string(
          '@define-color accent_color @green_1;@define-color accent_bg_color @green_5;'
        )
      end

      def load_break_light
        @break_provider.load_from_string(
          '@define-color accent_color @green_5;@define-color accent_bg_color @green_4;'
        )
      end
    end
  end
end
