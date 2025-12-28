# frozen_string_literal: true

# StatInfo - Statistics overview with graph
#
# Copyright 2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class StatInfo < Adw::Bin
      type_register

      MINUTE = 60
      HOUR = 3600
      DAY = 86_400

      attr_reader :info_state, :time_period

      def initialize
        super()

        @statistics = Services::Statistics.instance
        @info_state = nil
        @time_period = Services::TimePeriod::TODAY

        setup_ui
        set_state_from_period
      end

      def time_period=(value)
        @time_period = value
        set_state_from_period
      end

      private

      def setup_ui
        @main_box = Gtk::Box.new(:vertical, 24)
        @main_box.margin_top = 24
        @main_box.margin_bottom = 24
        @main_box.margin_start = 24
        @main_box.margin_end = 24

        # Overview group
        @overview_group = Adw::PreferencesGroup.new
        @overview_group.title = Services::TimePeriod.to_string(@time_period)

        # Stack for empty/info states
        @content_stack = Gtk::Stack.new
        @content_stack.transition_type = :crossfade

        # Empty state
        @empty_status = Adw::StatusPage.new
        @empty_status.icon_name = 'document-open-recent-symbolic'
        @empty_status.title = Flowtime._('No Data')
        @empty_status.description = Flowtime._('Start working to see your statistics')
        @content_stack.add_named(@empty_status, 'empty')

        # Info state with graph
        @info_box = Gtk::Box.new(:vertical, 12)
        @info_box.halign = :center

        @graph = StatGraph.new
        @info_box.append(@graph)

        @content_stack.add_named(@info_box, 'info')

        @overview_group.add(@content_stack)
        @main_box.append(@overview_group)

        self.child = @main_box
      end

      def format_description
        return unless @info_state

        if @info_state.worktime.zero? && @info_state.breaktime.zero?
          @content_stack.visible_child_name = 'empty'
          return
        end

        @content_stack.visible_child_name = 'info'

        formatted_worktime = format_time(@info_state.worktime)
        formatted_breaktime = format_time(@info_state.breaktime)

        @overview_group.description = Flowtime._(
          "You've worked #{formatted_worktime} and have taken a break during #{formatted_breaktime}."
        )
      end

      def format_time(seconds)
        if seconds < MINUTE
          unit = Flowtime._('seconds')
          "#{seconds} #{unit}"
        elsif seconds < HOUR
          unit = Flowtime._('minutes')
          format('%02d:%02d %s', seconds / MINUTE, seconds % MINUTE, unit)
        elsif seconds < DAY
          hours = seconds / HOUR
          minutes = (seconds % HOUR) / MINUTE

          unit = if hours == 1 && minutes.zero?
                   Flowtime._('hour')
                 else
                   Flowtime._('hours')
                 end

          format('%d:%02d %s', seconds / HOUR, minutes, unit)
        else
          days = seconds / DAY
          unit = days == 1 ? Flowtime._('day') : Flowtime._('days')
          "#{days} #{unit}"
        end
      end

      def set_state_from_period
        case @time_period
        when Services::TimePeriod::TODAY
          @info_state = @statistics.today
        when Services::TimePeriod::WEEK
          @info_state = @statistics.week
        when Services::TimePeriod::MONTH
          @info_state = @statistics.month
        when Services::TimePeriod::ALL
          @info_state = @statistics.total
        end

        @overview_group.title = Services::TimePeriod.to_string(@time_period)

        @graph.state_info = @info_state if @graph && @info_state

        @info_state.on_worktime_changed { format_description }
        @info_state.on_breaktime_changed { format_description }
        format_description
      end
    end
  end
end
