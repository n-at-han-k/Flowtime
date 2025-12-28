# frozen_string_literal: true

# Alarm - Break completion notification
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Services
    class Alarm
      attr_reader :timer

      def initialize(timer)
        @player = TonePlayer.instance
        @timer = nil
        self.timer = timer
      end

      def timer=(value)
        @timer = value
        @timer.on_done { on_timer_done }
      end

      private

      def on_timer_done
        app = Flowtime.app

        notification = Gio::Notification.new(Flowtime._('Break is over!'))
        notification.set_body(Flowtime._("Let's get back to work"))
        notification.set_priority(:normal)

        app.send_notification('Flowtime-Break-Done', notification)

        settings = Settings.instance
        @player.play_tone(settings.tone)
      end
    end
  end
end
