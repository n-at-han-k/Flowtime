# Flowtime (Ruby Edition)

A productivity application implementing the **Flowtime technique**, now ported to Ruby with GTK4 and libadwaita.

## About Flowtime

The Flowtime technique is an alternative to the Pomodoro technique, designed for people who work in "flow states". Instead of fixed break intervals, break time is calculated as a percentage of your work time (default: 25%).

**Example:**
- Work for 50 minutes → 10-minute break (with 20% break ratio)
- Work for 2 hours → 30-minute break

This allows you to maintain your focus without arbitrary break interruptions.

## Ruby Port

This is a Ruby port of the original Vala/GTK4 application. It uses:
- **Ruby GTK4 bindings** (`gtk4` gem)
- **libadwaita bindings** (`adwaita` gem)
- **Nokogiri** for XML persistence

## Requirements

### System Dependencies

```bash
# Debian/Ubuntu
sudo apt install libgtk-4-dev libadwaita-1-dev ruby-dev

# Fedora
sudo dnf install gtk4-devel libadwaita-devel ruby-devel

# Arch Linux
sudo pacman -S gtk4 libadwaita ruby
```

### Ruby Dependencies

```bash
bundle install
```

## Running

```bash
# Using rake
rake run

# Or directly
./bin/flowtime

# Or with Ruby
ruby bin/flowtime
```

## Project Structure

```
lib/
├── flowtime.rb                    # Main entry point
├── flowtime/
│   ├── application.rb             # GTK Application class
│   ├── xml_utils.rb               # XML helpers
│   ├── models/
│   │   ├── information_holder.rb  # Interface for time holders
│   │   ├── state.rb               # Aggregate statistics
│   │   ├── day.rb                 # Daily statistics
│   │   └── stat_object.rb         # View model for stats display
│   ├── services/
│   │   ├── timer.rb               # Core timer logic
│   │   ├── statistics.rb          # Statistics persistence
│   │   ├── settings.rb            # GSettings wrapper
│   │   ├── alarm.rb               # Break notifications
│   │   ├── tone_player.rb         # Audio playback
│   │   ├── color_provider.rb      # Theme colors
│   │   ├── screensaver.rb         # D-Bus screensaver
│   │   └── background_status_reporter.rb
│   └── widgets/
│       ├── window.rb              # Main window
│       ├── timer_page.rb          # Timer display
│       ├── stat_page.rb           # Statistics view
│       ├── stat_info.rb           # Statistics detail
│       ├── stat_graph.rb          # Pie chart widget
│       ├── stat_list.rb           # Statistics list
│       ├── stat_row.rb            # Statistics row
│       ├── stats_window.rb        # Statistics dialog
│       ├── preferences_window.rb  # Preferences dialog
│       └── sound_row.rb           # Sound selection
bin/
└── flowtime                       # Executable
```

## Features

- **Work/Break Timer** - Track work sessions with automatic break calculation
- **Statistics** - View daily, weekly, monthly, and all-time statistics
- **Pie Chart** - Visual representation of work/break ratio
- **CSV Export** - Export statistics to CSV format
- **Multiple Alert Tones** - Choose from various notification sounds
- **Screensaver Integration** - Activate screensaver during breaks
- **Autostart** - Automatically start timer after mode switch
- **Dark Mode Support** - Follows system theme

## Configuration

Settings are stored via GSettings with the schema `io.github.diegoivanme.flowtime`:
- `tone` - Alert sound selection
- `autostart` - Auto-start timer after mode switch
- `break-percentage` - Break time as % of work time (10-100)
- `months-saved` - Months of statistics to retain (1-6)
- `activate-screensaver` - Enable screensaver during breaks

## License

This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

See [COPYING](COPYING) for details.

## Credits

- **Original Author:** Diego Iván M.E
- **Artists:** Brage Fuglseth, David Lapshin
- **Sounds:** Mike Koenig, SoundBible
