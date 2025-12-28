# frozen_string_literal: true

# Timer - Core timer logic for work/break tracking
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Services
    # Timer modes
    module TimerMode
      WORK = :work
      BREAK = :break

      def self.to_string(mode)
        case mode
        when WORK then Flowtime._('Work')
        when BREAK then Flowtime._('Break')
        else raise ArgumentError, "Unknown timer mode: #{mode}"
        end
      end
    end

    class Timer
      INTERVAL_MILLISECONDS = 1000

      attr_reader :running, :seconds, :mode, :formatted_time

      def initialize
        @running = false
        @seconds = 0
        @mode = TimerMode::WORK
        @formatted_time = format_time
        @timeout_id = nil
        @last_datetime = nil
        @initial_breaktime = 0

        @updated_callbacks = []
        @done_callbacks = []
        @mode_changed_callbacks = []
        @running_changed_callbacks = []
      end

      def is_used?
        @running || @seconds > 0
      end

      def on_updated(&block)
        @updated_callbacks << block
      end

      def on_done(&block)
        @done_callbacks << block
      end

      def on_mode_changed(&block)
        @mode_changed_callbacks << block
      end

      def on_running_changed(&block)
        @running_changed_callbacks << block
      end

      def seconds=(value)
        @seconds = value
        @formatted_time = format_time
        emit_updated
      end

      def start
        @last_datetime = Time.now.utc
        @running = true
        emit_running_changed

        @timeout_id = GLib.timeout_add(INTERVAL_MILLISECONDS) do
          timeout
        end
      end

      def stop
        @running = false
        emit_running_changed

        return unless @timeout_id

        GLib.source_remove(@timeout_id)
        @timeout_id = nil
      end

      def next_mode
        stop
        @last_datetime = nil
        save_to_statistics

        settings = Settings.instance

        if @mode == TimerMode::WORK
          # Switch to break mode
          @initial_breaktime = (@seconds * settings.break_percentage / 100).to_i
          self.seconds = @initial_breaktime
          @mode = TimerMode::BREAK
        else
          # Switch to work mode
          self.seconds = 0
          @initial_breaktime = 0
          @mode = TimerMode::WORK
        end

        emit_mode_changed

        start if settings.autostart
      end

      def save_to_statistics
        statistics = Statistics.instance
        if @mode == TimerMode::WORK
          statistics.add_time_to_mode(@mode, @seconds)
        else
          statistics.add_time_to_mode(@mode, @initial_breaktime - @seconds)
        end
      end

      def cleanup
        stop
        save_to_statistics
      end

      private

      def format_time
        format('%02d:%02d', @seconds / 60, @seconds % 60)
      end

      def emit_updated
        @updated_callbacks.each(&:call)
      end

      def emit_done
        @done_callbacks.each(&:call)
      end

      def emit_mode_changed
        @mode_changed_callbacks.each(&:call)
      end

      def emit_running_changed
        @running_changed_callbacks.each(&:call)
      end

      def timeout
        return false unless @running

        current_time = Time.now.utc
        @last_datetime ||= current_time

        # Get difference in seconds
        time_seconds = (current_time - @last_datetime).to_i

        case @mode
        when TimerMode::WORK
          self.seconds = @seconds + time_seconds
        when TimerMode::BREAK
          if time_seconds >= @seconds
            self.seconds = 0
            @running = false
            emit_running_changed
            emit_done
            return false
          else
            self.seconds = @seconds - time_seconds
          end
        end

        @last_datetime = current_time
        true
      end
    end
  end
end
