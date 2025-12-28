# frozen_string_literal: true

# StatsWindow - Detailed statistics dialog
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class StatsWindow < Adw::Dialog
      type_register

      def initialize
        super()

        @statistics = Services::Statistics.instance

        self.title = Flowtime._('Statistics Details')
        self.content_width = 400
        self.content_height = 500

        setup_ui
        populate_lists
      end

      private

      def setup_ui
        # Header bar
        @header = Adw::HeaderBar.new

        @save_button = Gtk::Button.new(label: Flowtime._('Export CSV'))
        @save_button.add_css_class('suggested-action')
        @save_button.signal_connect('clicked') { on_save_button_clicked }
        @header.pack_end(@save_button)

        # Content stack
        @content_stack = Gtk::Stack.new
        @content_stack.transition_type = :crossfade

        # Empty state
        @empty_status = Adw::StatusPage.new
        @empty_status.icon_name = 'document-open-recent-symbolic'
        @empty_status.title = Flowtime._('No Data')
        @empty_status.description = Flowtime._('Start working to see your statistics')
        @content_stack.add_named(@empty_status, 'empty')

        # Main content with lists
        @scroll = Gtk::ScrolledWindow.new
        @scroll.hscrollbar_policy = :never
        @scroll.vscrollbar_policy = :automatic

        @main_box = Gtk::Box.new(:vertical, 24)
        @main_box.margin_top = 24
        @main_box.margin_bottom = 24
        @main_box.margin_start = 12
        @main_box.margin_end = 12

        # Work list
        @work_list = StatList.new
        @work_list.title = Flowtime._('Work Time')
        @main_box.append(@work_list)

        # Break list
        @break_list = StatList.new
        @break_list.title = Flowtime._('Break Time')
        @main_box.append(@break_list)

        @scroll.child = @main_box
        @content_stack.add_named(@scroll, 'content')

        # Toolbar view
        @toolbar_view = Adw::ToolbarView.new
        @toolbar_view.add_top_bar(@header)
        @toolbar_view.content = @content_stack

        self.child = @toolbar_view
      end

      def populate_lists
        if @statistics.total.worktime.zero?
          @content_stack.visible_child_name = 'empty'
          @save_button.visible = false
          return
        end

        @content_stack.visible_child_name = 'content'

        @statistics.all_days.each do |day|
          work_object = Models::StatObject.new(day.date, day.worktime)
          @work_list.append(work_object)

          break_object = Models::StatObject.new(day.date, day.breaktime)
          @break_list.append(break_object)
        end

        unless @statistics.all_days.empty?
          @work_list.description = Flowtime._(
            "#{@statistics.productive_day} is your most productive day of the week"
          )
        end
      end

      def on_save_button_clicked
        dialog = Gtk::FileDialog.new
        dialog.modal = true
        dialog.title = Flowtime._('Export Statistics')

        dialog.save(parent_window, nil) do |_dialog, result|
          begin
            file = dialog.save_finish(result)
            save_as_csv(file) if file
          rescue StandardError => e
            warn "Failed to save file: #{e.message}"
          end
        end
      end

      def parent_window
        widget = self
        widget = widget.parent while widget && !widget.is_a?(Gtk::Window)
        widget
      end

      def save_as_csv(file)
        csv_content = "date,worktime,breaktime\n"

        @statistics.all_days.each do |day|
          work_object = Models::StatObject.new(day.date, day.worktime)
          break_object = Models::StatObject.new(day.date, day.breaktime)

          csv_content += "\"#{work_object.date}\",\"#{work_object.time}\",\"#{break_object.time}\"\n"
        end

        File.write(file.path, csv_content)
      rescue StandardError => e
        warn "Failed to save CSV: #{e.message}"
      end
    end
  end
end
