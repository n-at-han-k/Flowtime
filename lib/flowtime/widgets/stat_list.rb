# frozen_string_literal: true

# StatList - List of statistics entries
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class StatList < Adw::PreferencesGroup
      type_register

      attr_reader :list_model, :description

      def initialize
        super()

        @items = []
        @listbox = Gtk::ListBox.new
        @listbox.selection_mode = :none
        @listbox.add_css_class('boxed-list')

        add(@listbox)
      end

      def description=(value)
        super(value)
      end

      def append(stat_object)
        @items << stat_object

        row = StatRow.new
        row.date = stat_object.date
        row.time = stat_object.time

        @listbox.append(row)
      end
    end
  end
end
