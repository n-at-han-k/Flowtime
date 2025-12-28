# frozen_string_literal: true

# StatObject - View model for displaying statistics with formatted time
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Models
    class StatObject
      MINUTE = 60
      HOUR = 3600
      DAY = 86_400

      attr_reader :date, :time

      def initialize(date_time, time_seconds)
        @date = date_time.strftime('%x')
        @time = format_time(time_seconds)
      end

      private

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
    end
  end
end
