# frozen_string_literal: true

# InformationHolder - Interface for objects holding work/break time information
#
# Copyright 2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Models
    # Module to be included by classes that hold work/break time information
    module InformationHolder
      attr_accessor :worktime, :breaktime

      def initialize_information_holder
        @worktime = 0
        @breaktime = 0
        @worktime_callbacks = []
        @breaktime_callbacks = []
      end

      def on_worktime_changed(&block)
        @worktime_callbacks << block
      end

      def on_breaktime_changed(&block)
        @breaktime_callbacks << block
      end

      def worktime=(value)
        @worktime = value
        @worktime_callbacks&.each { |cb| cb.call(value) }
      end

      def breaktime=(value)
        @breaktime = value
        @breaktime_callbacks&.each { |cb| cb.call(value) }
      end
    end
  end
end
