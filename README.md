# Time Tracker

A minimalist yet comprehensive Flutter application for tracking time spent on projects and tasks. Built with Material Design 3 and optimized for web, Android, and iOS platforms.

## Features

- **Project & Task Management**: Create, view, and delete projects and tasks
- **Time Tracking**: Log time entries with project, task, date, start time, end time, and descriptions
- **Reporting**: View all entries or summary by project
- **Persistence**: All data stored locally using SharedPreferences
- **Responsive UI**: Works seamlessly across mobile and web platforms

## Screenshots

The app includes:
- Home screen with tabs for all entries and project summaries
- Project and task management interface
- Time entry dialog with validation
- Material Design 3 UI with amber theme

## Technical Implementation

### Architecture

- **State Management**: Provider pattern
- **Storage**: SharedPreferences with JSON serialization
- **UI**: Flutter Material 3 components
- **Navigation**: Standard Flutter Navigator

### Key Components

- **Models**: Project, Task, and TimeEntry
- **Provider**: TimeEntryProvider as single source of truth
- **Screens**: Home, All Entries, Grouped by Projects, Project/Task Management
- **Dialogs**: Add Time Entry Dialog with form validation

## Getting Started

1. Ensure you have Flutter installed
2. Clone this repository
3. Install dependencies:
   ```
   flutter pub get
   ```
4. Run the application:
   ```
   flutter run -d chrome  # For web
   flutter run            # For mobile emulator/device
   ```

## Usage Guide

1. First, create projects and tasks using the menu icon
2. Add time entries by tapping the + button
3. Select a project, task, date, and time range
4. View all entries or summaries by switching tabs
5. Delete entries or projects as needed

## Dependencies

- **provider**: ^6.0.5 - For state management
- **shared_preferences**: ^2.2.0 - For local storage
- **uuid**: ^4.0.0 - For unique ID generation
