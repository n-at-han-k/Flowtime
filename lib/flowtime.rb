# frozen_string_literal: true

# Flowtime - A productivity application implementing the Flowtime technique
#
# Copyright 2021-2024 Diego Iván
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
# SPDX-License-Identifier: GPL-3.0-or-later

require 'gtk4'
require 'adwaita'
require 'nokogiri'

module Flowtime
  VERSION = '6.5'
  APP_ID = 'io.github.diegoivanme.flowtime'
  GETTEXT_PACKAGE = 'flowtime'

  class << self
    attr_accessor :app
  end

  # Helper for i18n (internationalization)
  def self._(text)
    # In a full implementation, this would use gettext
    text
  end
end

# Load all components
require_relative 'flowtime/xml_utils'
require_relative 'flowtime/models/information_holder'
require_relative 'flowtime/models/state'
require_relative 'flowtime/models/day'
require_relative 'flowtime/models/stat_object'
require_relative 'flowtime/services/settings'
require_relative 'flowtime/services/timer'
require_relative 'flowtime/services/statistics'
require_relative 'flowtime/services/tone_player'
require_relative 'flowtime/services/alarm'
require_relative 'flowtime/services/color_provider'
require_relative 'flowtime/services/screensaver'
require_relative 'flowtime/services/background_status_reporter'
require_relative 'flowtime/widgets/stat_graph'
require_relative 'flowtime/widgets/stat_row'
require_relative 'flowtime/widgets/stat_list'
require_relative 'flowtime/widgets/stat_info'
require_relative 'flowtime/widgets/stats_window'
require_relative 'flowtime/widgets/sound_row'
require_relative 'flowtime/widgets/timer_page'
require_relative 'flowtime/widgets/stat_page'
require_relative 'flowtime/widgets/preferences_window'
require_relative 'flowtime/widgets/window'
require_relative 'flowtime/application'
