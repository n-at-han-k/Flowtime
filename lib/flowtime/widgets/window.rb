# frozen_string_literal: true

# Window - Main application window
#
# Copyright 2021-2023 Diego Iván
#
# SPDX-License-Identifier: GPL-3.0-or-later

module Flowtime
  module Widgets
    class Window < Adw::ApplicationWindow
      type_register

      attr_reader :distraction_free

      def initialize(app)
        super(application: app)

        @timer = Services::Timer.new
        @screensaver = nil
        @distraction_free = false

        setup_ui
        setup_animations
        init_services
        setup_signals
      end

      def distraction_free=(value)
        return if value == @distraction_free

        @distraction_free = value
        distraction_free_transition
      end

      def show_preferences
        PreferencesWindow.new(self, @screensaver)
      end

      def query_quit(&block)
        unless @timer.running
          @timer.save_to_statistics
          block&.call(true)
          return
        end

        dialog = Adw::AlertDialog.new(
          Flowtime._('There is a timer active'),
          Flowtime._('Do you want to quit?')
        )
        dialog.close_response = 'cancel'

        dialog.add_response('cancel', Flowtime._('Cancel'))
        dialog.add_response('hide', Flowtime._('Hide window'))
        dialog.add_response('quit', Flowtime._('Quit'))

        dialog.set_response_appearance('quit', :destructive)

        dialog.signal_connect('response') do |_, response|
          case response
          when 'quit'
            @timer.save_to_statistics
            block&.call(true)
          when 'hide'
            hide
            block&.call(false)
          else
            block&.call(false)
          end
        end

        dialog.present(self)
      end

      def query_save_for_shutdown
        @timer.save_to_statistics
      end

      private

      def setup_ui
        self.title = 'Flowtime'
        self.default_width = 400
        self.default_height = 600

        # Navigation view
        @navigation_view = Adw::NavigationView.new

        # Main page with view stack
        @main_page = Adw::NavigationPage.new
        @main_page.title = 'Flowtime'

        # Toolbar view
        @toolbar_view = Adw::ToolbarView.new

        # Header bar
        @header = Adw::HeaderBar.new
        @toolbar_view.add_top_bar(@header)

        # View switcher in header
        @view_switcher = Adw::ViewSwitcher.new
        @view_switcher.policy = :wide
        @header.title_widget = @view_switcher

        # View stack
        @view_stack = Adw::ViewStack.new
        @view_stack.vexpand = true

        # Timer page
        @timer_page = TimerPage.new
        @timer_page.timer = @timer
        @view_stack.add_titled_with_icon(@timer_page, 'timer', Flowtime._('Timer'), 'timer-symbolic')

        # Statistics page
        @stat_page = StatPage.new
        @view_stack.add_titled_with_icon(@stat_page, 'statistics', Flowtime._('Statistics'), 'view-list-symbolic')

        @view_switcher.stack = @view_stack
        @toolbar_view.content = @view_stack

        # View switcher bar for narrow windows
        @switcher_bar = Adw::ViewSwitcherBar.new
        @switcher_bar.stack = @view_stack
        @toolbar_view.add_bottom_bar(@switcher_bar)

        # Bind reveal property
        @view_stack.bind_property('visible-child-name', @switcher_bar, 'reveal',
                                  GLib::BindingFlags::SYNC_CREATE) do |_, _|
          # Reveal switcher bar in narrow mode
          false # Let Adwaita handle this automatically
        end

        @main_page.child = @toolbar_view
        @navigation_view.push(@main_page)

        # Overview page for statistics detail
        @overview_page = Adw::NavigationPage.new
        @overview_page.title = Flowtime._('Overview')
        @overview_page.tag = 'overview'

        @overview_toolbar = Adw::ToolbarView.new
        @overview_header = Adw::HeaderBar.new
        @overview_toolbar.add_top_bar(@overview_header)

        @overview_info = StatInfo.new
        @overview_toolbar.content = @overview_info
        @overview_page.child = @overview_toolbar

        @navigation_view.add(@overview_page)

        self.content = @navigation_view

        # Handle stat page period selection
        @stat_page.on_period_changed do
          @overview_info.time_period = @stat_page.selected_period
          @navigation_view.pop
          @navigation_view.push_by_tag('overview')
        end
      end

      def setup_animations
        # Animation for distraction-free mode transitions
        @hide_opacity = 1.0
        @show_opacity = 1.0
      end

      def init_services
        @background_reporter = Services::BackgroundStatusReporter.new(@timer)
        @alarm = Services::Alarm.new(@timer)

        color_provider = Services::ColorProvider.instance
        @timer.on_mode_changed { color_provider.mode = @timer.mode }

        begin
          @screensaver = Services::Screensaver.new(@timer)
        rescue StandardError => e
          warn "Screensaver initialization failed: #{e.message}"
        end
      end

      def setup_signals
        signal_connect('close-request') { on_close_request }
      end

      def distraction_free_transition
        # Simplified distraction-free mode toggle
        @view_switcher.visible = !@distraction_free
        @switcher_bar.visible = !@distraction_free

        @view_stack.visible_child_name = 'timer' if @distraction_free
      end

      def on_close_request
        if !@timer.running || @timer.seconds.zero?
          @timer.save_to_statistics
          false # Allow close
        else
          # Timer is running, just hide the window
          hide
          true # Prevent close
        end
      end
    end
  end
end
