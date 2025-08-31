# Sequence Timer App

A Flutter mobile app for creating groups of timers that run sequentially in a loop until stopped. Perfect for workout routines, study sessions, cooking, or any activity that requires timed intervals.

## Features

### ✨ Core Features
- **Timer Groups**: Create groups containing multiple timers
- **Sequential Execution**: Timers run one after another automatically
- **Continuous Looping**: When the last timer finishes, the group restarts from the first timer
- **Sound Notifications**: Audio alert plays when each timer completes
- **Full Control**: Start, pause, and stop timer groups

### 📱 User Interface
- **Home Screen**: List of all saved timer groups with quick start options
- **Group Management**: Create, edit, and delete timer groups
- **Timer Management**: Add, edit, remove, and reorder timers within groups
- **Active Timer View**: Large countdown display with progress indicator
- **Real-time Updates**: Live progress tracking and timer status

### 💾 Data Storage
- **Local Storage**: All data saved locally using SQLite
- **Persistent Groups**: Timer groups are saved and available across app sessions
- **No Internet Required**: Fully offline functionality

## Screenshots

The app includes three main screens:
1. **Home Screen**: Shows all timer groups with options to start, edit, or delete
2. **Group Detail Screen**: Create/edit timer groups and manage individual timers
3. **Active Timer Screen**: Large countdown display with controls and progress tracking

## Installation & Setup

### Prerequisites
- Flutter 3.7.2 or higher
- Android SDK (for Android builds)
- Xcode (for iOS builds, macOS only)

### Setup Instructions

1. **Clone or download the project**
   ```bash
   git clone https://github.com/Abdalrhman-Olimat/sequence_timer_app
   cd sequence_timer_app
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Verify Flutter installation**
   ```bash
   flutter doctor
   ```

4. **Run the app**
   ```bash
   # For development with hot reload
   flutter run
   
   # For release build
   flutter build apk --release  # Android
   flutter build ios --release  # iOS
   ```

### Dependencies

The app uses the following key dependencies:
- `sqflite`: Local SQLite database for data persistence
- `provider`: State management for reactive UI updates
- `audioplayers`: Audio notifications for timer completion
- `path`: File path utilities for database management

## Usage Guide

### Creating Your First Timer Group

1. **Launch the app** - You'll see the home screen with "No timer groups yet"
2. **Tap the '+' button** to create a new group
3. **Enter a group name** (e.g., "Workout Routine")
4. **Add timers**:
   - Tap "Add Timer"
   - Enter timer name (e.g., "Push-ups")
   - Set duration in minutes and seconds
   - Repeat for all timers in your sequence
5. **Save the group** by tapping "Save"

### Running a Timer Group

1. **From the home screen**, find your timer group
2. **Tap the play button** (▶️) to start the group
3. **Watch the countdown** with the large circular progress indicator
4. **Use controls**:
   - **Pause/Resume**: Pause and resume the current timer
   - **Skip**: Jump to the next timer in the sequence
   - **Stop**: End the timer group and return to home

### Managing Timer Groups

- **Edit**: Tap on a group or use the menu (⋮) → Edit
- **Delete**: Use the menu (⋮) → Delete
- **Reorder timers**: In edit mode, drag timers using the handle (☰)

## Example Use Cases

### Workout Routine
```
Group: "HIIT Workout"
- Warm-up: 2 minutes
- High Intensity: 30 seconds
- Rest: 30 seconds
- High Intensity: 30 seconds
- Rest: 30 seconds
- Cool-down: 2 minutes
```

### Study Session
```
Group: "Pomodoro Study"
- Study: 25 minutes
- Short Break: 5 minutes
- Study: 25 minutes
- Short Break: 5 minutes
- Study: 25 minutes
- Long Break: 15 minutes
```

### Cooking
```
Group: "Pasta Dinner"
- Boil Water: 5 minutes
- Cook Pasta: 12 minutes
- Prepare Sauce: 8 minutes
- Rest/Serve: 2 minutes
```

## Technical Architecture

### Project Structure
```
lib/
├── models/
│   ├── timer_group.dart    # Timer group data model
│   └── timer_item.dart     # Individual timer data model
├── services/
│   ├── database_helper.dart # SQLite database operations
│   ├── timer_service.dart   # Timer execution and state management
│   └── audio_service.dart   # Sound notification handling
├── screens/
│   ├── home_screen.dart           # Main screen with group list
│   ├── group_detail_screen.dart   # Create/edit timer groups
│   └── active_timer_screen.dart   # Running timer display
└── main.dart               # App entry point and setup
```

### Key Components

- **TimerService**: Manages timer execution, state, and progression through timer sequences
- **DatabaseHelper**: Handles all SQLite operations for persistent storage
- **AudioService**: Manages sound notifications using system sounds
- **Provider Pattern**: Used for state management and reactive UI updates

## Development Notes

### Code Quality
- Well-commented code with clear documentation
- Proper error handling with user-friendly messages
- Clean separation of concerns with dedicated service classes
- Responsive UI design for different screen sizes

### Performance
- Efficient database queries with proper indexing
- Minimal resource usage during timer execution
- Optimized UI updates using Provider for state management

### Customization
The app is designed to be easily extensible:
- Add new timer types or properties
- Implement additional notification methods
- Add export/import functionality for timer groups
- Integrate with fitness trackers or other apps

## Troubleshooting

### Common Issues

1. **App won't build**
   - Run `flutter clean` and `flutter pub get`
   - Verify Flutter installation with `flutter doctor`

2. **No sound notifications**
   - Check device volume settings
   - Verify app has audio permissions
   - Test on physical device (emulator may not play sounds)

3. **Database errors**
   - Clear app data or reinstall
   - Check device storage space

### Support
For issues or feature requests, please check the project's issue tracker or documentation.

## License

This project is open source and available under the MIT License.
