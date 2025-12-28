# frozen_string_literal: true

# StatGraph - Visual pie chart for work/break statistics
#
# Copyright 2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class StatGraph < Gtk::Widget
      DEFAULT_SIZE = 170
      FULL_CIRCLE = Math::PI * 2

      type_register

      class << self
        def init
          set_css_name('graph')
        end
      end

      def initialize
        super()

        @state_info = nil
        self.accessible_role = :img
      end

      def state_info=(value)
        @state_info = value

        value.on_worktime_changed { queue_draw }
        value.on_breaktime_changed { queue_draw }

        queue_draw
      end

      def state_info
        @state_info
      end

      def do_snapshot(snapshot)
        return unless @state_info

        bounds = Graphene::Rect.alloc
        bounds.init(0, 0, DEFAULT_SIZE, DEFAULT_SIZE)

        ctx = snapshot.append_cairo(bounds)

        worktime = @state_info.worktime
        breaktime = @state_info.breaktime

        return if worktime.zero? && breaktime.zero?

        x = DEFAULT_SIZE * 0.5
        y = DEFAULT_SIZE * 0.5
        radius = DEFAULT_SIZE * 0.5

        total_time = worktime + breaktime
        worktime_proportion = worktime.to_f / total_time
        worktime_angle = worktime_proportion * FULL_CIRCLE

        color_provider = Services::ColorProvider.instance
        work_color = color_provider.work_accent
        break_color = color_provider.break_accent

        # Draw work portion
        ctx.set_source_rgba(work_color.red, work_color.green, work_color.blue, 1)
        ctx.line_to(x, y)
        ctx.arc(x, y, radius, 0, worktime_angle)
        ctx.line_to(x, y)
        ctx.fill
        ctx.stroke

        # Draw break portion
        ctx.set_source_rgba(break_color.red, break_color.green, break_color.blue, 1)
        ctx.line_to(x, y)
        ctx.arc_negative(x, y, radius, 0, worktime_angle)
        ctx.line_to(x, y)
        ctx.fill
        ctx.stroke
      end

      def do_measure(orientation, _for_size)
        [DEFAULT_SIZE, DEFAULT_SIZE, -1, -1]
      end

      def do_get_request_mode
        :constant_size
      end
    end
  end
end
