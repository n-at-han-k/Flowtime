# frozen_string_literal: true

# XmlUtils - XML helper functions
#
# Copyright 2022 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module XmlUtils
    module_function

    # Get the text content node from an XML element
    # @param node [Nokogiri::XML::Node] The XML node
    # @param node_name [String] Expected node name for validation
    # @return [Nokogiri::XML::Node] The text content node
    def get_content_node(node, node_name)
      raise ArgumentError, "Expected node name '#{node_name}', got '#{node.name}'" unless node.name == node_name

      node.children.find { |child| child.text? } || node
    end
  end
end
