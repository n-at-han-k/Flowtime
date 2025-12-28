# frozen_string_literal: true

# TimerPage - Timer display and controls
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class TimerPage < Adw::Bin
      type_register

      attr_reader :timer

      def initialize
        super()

        @timer = nil
        setup_ui
      end

      def timer=(value)
        @timer = value

        @timer.on_updated { update_time_label }
        @timer.on_running_changed { on_running_changed }
        @timer.on_mode_changed { update_labels }

        on_running_changed
        update_labels
        update_time_label
      end

      def seconds
        @timer&.seconds || 0
      end

      private

      def setup_ui
        @main_box = Gtk::Box.new(:vertical, 24)
        @main_box.valign = :center
        @main_box.halign = :center
        @main_box.vexpand = true

        # Stage label
        @stage_label = Gtk::Label.new(Flowtime._('Work Stage'))
        @stage_label.add_css_class('title-1')
        @main_box.append(@stage_label)

        # Time label
        @time_label = Gtk::Label.new('00:00')
        @time_label.add_css_class('display-time')
        # Add custom CSS for large time display
        css_provider = Gtk::CssProvider.new
        css_provider.load_from_string('.display-time { font-size: 72px; font-weight: bold; font-family: monospace; }')
        @time_label.style_context.add_provider(css_provider, Gtk::STYLE_PROVIDER_PRIORITY_APPLICATION)
        @main_box.append(@time_label)

        # Button box
        @button_box = Gtk::Box.new(:horizontal, 12)
        @button_box.halign = :center
        @button_box.margin_top = 24

        # Pause/Play button
        @pause_button = Gtk::Button.new
        @pause_button.icon_name = 'media-playback-start-symbolic'
        @pause_button.tooltip_text = Flowtime._('Start Timer')
        @pause_button.add_css_class('circular')
        @pause_button.add_css_class('suggested-action')
        @pause_button.add_css_class('large-button')

        pause_css = Gtk::CssProvider.new
        pause_css.load_from_string('.large-button { min-width: 64px; min-height: 64px; }')
        @pause_button.style_context.add_provider(pause_css, Gtk::STYLE_PROVIDER_PRIORITY_APPLICATION)

        @pause_button.signal_connect('clicked') { on_pause_button_clicked }
        @button_box.append(@pause_button)

        # Next button
        @next_button = Gtk::Button.new
        @next_button.icon_name = 'media-skip-forward-symbolic'
        @next_button.tooltip_text = Flowtime._('Next Stage')
        @next_button.add_css_class('circular')

        next_css = Gtk::CssProvider.new
        next_css.load_from_string('.circular { min-width: 48px; min-height: 48px; }')
        @next_button.style_context.add_provider(next_css, Gtk::STYLE_PROVIDER_PRIORITY_APPLICATION)

        @next_button.signal_connect('clicked') { on_next_button_clicked }
        @button_box.append(@next_button)

        @main_box.append(@button_box)

        self.child = @main_box
      end

      def update_time_label
        @time_label.label = @timer&.formatted_time || '00:00'
      end

      def update_labels
        if @timer&.mode == Services::TimerMode::WORK
          @stage_label.label = Flowtime._('Work Stage')
        else
          @stage_label.label = Flowtime._('Break Stage')
        end
      end

      def on_running_changed
        if @timer&.running
          @pause_button.icon_name = 'media-playback-pause-symbolic'
          @pause_button.tooltip_text = Flowtime._('Pause Timer')
        else
          @pause_button.icon_name = 'media-playback-start-symbolic'
          @pause_button.tooltip_text = Flowtime._('Start Timer')
        end
      end

      def on_pause_button_clicked
        return unless @timer

        if @timer.running
          @timer.stop
        else
          @timer.start
        end
      end

      def on_next_button_clicked
        @timer&.next_mode
      end
    end
  end
end
