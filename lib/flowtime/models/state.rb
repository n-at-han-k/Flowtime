# frozen_string_literal: true

# State - Represents aggregate statistics (total, weekly, monthly)
#
# Copyright 2022-2023 Diego Iván <diegoivan.mae@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Models
    class State
      include InformationHolder

      def initialize
        initialize_information_holder
      end
    end
  end
end
