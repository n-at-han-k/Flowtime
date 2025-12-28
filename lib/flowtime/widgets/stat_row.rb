# frozen_string_literal: true

# StatRow - Individual statistics row display
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class StatRow < Adw::Bin
      type_register

      def initialize
        super()

        @box = Gtk::Box.new(:horizontal, 12)
        @box.margin_top = 12
        @box.margin_bottom = 12
        @box.margin_start = 12
        @box.margin_end = 12

        @date_label = Gtk::Label.new
        @date_label.add_css_class('dim-label')
        @date_label.hexpand = true
        @date_label.halign = :start

        @time_label = Gtk::Label.new
        @time_label.halign = :end

        @box.append(@date_label)
        @box.append(@time_label)

        self.child = @box
      end

      def date
        @date_label.label
      end

      def date=(value)
        @date_label.label = value
      end

      def time
        @time_label.label
      end

      def time=(value)
        @time_label.label = value
      end
    end
  end
end
