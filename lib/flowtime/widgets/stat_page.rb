# frozen_string_literal: true

# StatPage - Statistics page with period selection
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class TimePeriodRow < Adw::ActionRow
      type_register

      attr_reader :time_period

      def initialize(time_period)
        super()

        @time_period = time_period
        self.title = Services::TimePeriod.to_string(time_period)
        self.activatable = true

        arrow = Gtk::Image.from_icon_name('go-next-symbolic')
        add_suffix(arrow)
      end
    end

    class StatPage < Adw::Bin
      type_register

      attr_reader :selected_period

      def initialize
        super()

        @selected_period = Services::TimePeriod::TODAY
        @period_changed_callbacks = []

        setup_ui
      end

      def on_period_changed(&block)
        @period_changed_callbacks << block
      end

      private

      def setup_ui
        @main_box = Gtk::Box.new(:vertical, 24)
        @main_box.margin_top = 24
        @main_box.margin_bottom = 24
        @main_box.margin_start = 12
        @main_box.margin_end = 12

        # Period selection group
        @period_group = Adw::PreferencesGroup.new
        @period_group.title = Flowtime._('Time Period')

        @listbox = Gtk::ListBox.new
        @listbox.selection_mode = :none
        @listbox.add_css_class('boxed-list')
        @listbox.signal_connect('row-activated') { |_, row| on_row_activated(row) }

        # Add period rows
        [
          Services::TimePeriod::TODAY,
          Services::TimePeriod::WEEK,
          Services::TimePeriod::MONTH,
          Services::TimePeriod::ALL
        ].each do |period|
          row = TimePeriodRow.new(period)
          @listbox.append(row)
        end

        @period_group.add(@listbox)
        @main_box.append(@period_group)

        # Details button
        @details_button = Gtk::Button.new(label: Flowtime._('View Details'))
        @details_button.halign = :center
        @details_button.add_css_class('pill')
        @details_button.signal_connect('clicked') { on_details_button_clicked }
        @main_box.append(@details_button)

        self.child = @main_box
      end

      def on_row_activated(row)
        return unless row.is_a?(TimePeriodRow)

        @selected_period = row.time_period
        @period_changed_callbacks.each(&:call)
      end

      def on_details_button_clicked
        stat_window = StatsWindow.new
        stat_window.present(root)
      end
    end
  end
end
