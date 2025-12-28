# frozen_string_literal: true

# Day - Represents a day's work/break statistics
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Models
    class Day
      include InformationHolder

      attr_reader :node, :date

      def initialize(node: nil)
        initialize_information_holder

        if node
          init_from_xml(node)
        else
          init_new
        end
      end

      def day_of_week
        @date.strftime('%A')
      end

      def date=(value)
        @date = value
        @node['date'] = value.iso8601 if @node
      end

      def worktime=(value)
        @worktime = value
        @worktime_node.content = value.to_s if @worktime_node
        @worktime_callbacks&.each { |cb| cb.call(value) }
      end

      def breaktime=(value)
        @breaktime = value
        @breaktime_node.content = value.to_s if @breaktime_node
        @breaktime_callbacks&.each { |cb| cb.call(value) }
      end

      def unlink
        @node.remove if @node
      end

      # Create XML representation
      def to_xml(doc)
        return @node if @node

        @node = Nokogiri::XML::Node.new('day', doc)
        @node['date'] = @date.iso8601

        @worktime_node = Nokogiri::XML::Node.new('worktime', doc)
        @worktime_node.content = @worktime.to_s
        @node.add_child(@worktime_node)

        @breaktime_node = Nokogiri::XML::Node.new('breaktime', doc)
        @breaktime_node.content = @breaktime.to_s
        @node.add_child(@breaktime_node)

        @node
      end

      private

      def init_new
        @date = Time.now
        @node = nil
        @worktime_node = nil
        @breaktime_node = nil
      end

      def init_from_xml(node)
        @node = node
        @date = Time.iso8601(node['date'])

        node.element_children.each do |child|
          case child.name
          when 'worktime'
            @worktime_node = child
            @worktime = child.content.to_i
          when 'breaktime'
            @breaktime_node = child
            @breaktime = child.content.to_i
          end
        end
      end
    end
  end
end
