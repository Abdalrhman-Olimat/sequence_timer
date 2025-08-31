# Development Guide

## Project Architecture

### Overview
The Sequence Timer app follows a clean architecture pattern with clear separation of concerns:

- **Models**: Data structures for timer groups and individual timers
- **Services**: Business logic for database operations, timer execution, and audio
- **Screens**: UI components and user interaction handling
- **State Management**: Provider pattern for reactive UI updates

### Key Design Decisions

1. **SQLite for Local Storage**: Ensures data persistence without internet dependency
2. **Provider for State Management**: Simple, efficient state management for timer execution
3. **Service Layer**: Abstraction of business logic from UI components
4. **Modular Structure**: Easy to extend and maintain

## Adding New Features

### Adding a New Timer Property

1. Update the `TimerItem` model in `lib/models/timer_item.dart`
2. Modify database schema in `DatabaseHelper._onCreate()`
3. Update CRUD operations in `DatabaseHelper`
4. Modify UI in `GroupDetailScreen._TimerDialog`

### Adding New Audio Notifications

1. Extend `AudioService` in `lib/services/audio_service.dart`
2. Add new sound triggers in `TimerService`
3. Consider user preferences for different sound types

### Custom Timer Types

1. Create new timer type enum
2. Extend `TimerItem` model with type property
3. Update UI to show different timer types
4. Modify execution logic in `TimerService`

## Database Schema

### timer_groups
- `id` INTEGER PRIMARY KEY AUTOINCREMENT
- `name` TEXT NOT NULL

### timers
- `id` INTEGER PRIMARY KEY AUTOINCREMENT
- `name` TEXT NOT NULL
- `duration_in_seconds` INTEGER NOT NULL
- `group_id` INTEGER NOT NULL (Foreign Key)

## Testing Strategy

### Unit Tests
- Model serialization/deserialization
- Database operations
- Timer calculation logic

### Widget Tests
- Screen navigation
- User input validation
- State updates

### Integration Tests
- Full timer execution flow
- Database persistence
- Audio notifications

## Performance Considerations

### Memory Management
- Dispose of timers and audio players properly
- Use const constructors where possible
- Minimize widget rebuilds with Provider

### Database Optimization
- Use transactions for batch operations
- Index frequently queried columns
- Lazy load timer data when needed

## Build & Deployment

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS (macOS only)
```bash
flutter build ios --release
```

### Development
```bash
flutter run --debug
flutter run --profile  # For performance testing
```
