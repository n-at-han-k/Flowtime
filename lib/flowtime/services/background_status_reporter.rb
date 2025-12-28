# frozen_string_literal: true

# BackgroundStatusReporter - Reports timer status to system
#
# Copyright 2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Services
    class BackgroundStatusReporter
      attr_reader :timer

      def initialize(timer)
        @timer = nil
        @portal = nil

        begin
          # Try to use XDG Portal if available
          @portal = Xdp::Portal.new
        rescue StandardError
          # Portal not available, status reporting disabled
          @portal = nil
        end

        self.timer = timer
      end

      def timer=(value)
        @timer = value
        @timer.on_updated { on_timer_updated }
      end

      private

      def on_timer_updated
        return unless @portal

        status = case @timer.mode
                 when TimerMode::BREAK
                   if @timer.seconds.zero?
                     Flowtime._('Break is over!')
                   else
                     Flowtime._("Break Stage: #{@timer.formatted_time}")
                   end
                 when TimerMode::WORK
                   Flowtime._("Work Stage: #{@timer.formatted_time}")
                 end

        begin
          @portal.set_background_status(status, nil)
        rescue StandardError => e
          warn "Updating background status failed: #{e.message}"
        end
      end
    end
  end
end
