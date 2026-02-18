# BurnedNotes - iOS Note Swiper App

A Tinder-style iOS app for reviewing your notes. Swipe right to keep, swipe left to delete, with AI-generated summaries for each note.

## Features

- **Tinder-Style Swiping**: Swipe right to keep notes, swipe left to delete them
- **AI Summaries**: Automatically generates concise descriptions (< 5 sentences) of each note
- **iOS Notes Integration**: Accesses your reminders/notes stored in iOS
- **Beautiful UI**: Modern SwiftUI interface with gradient cards and smooth animations
- **Progress Tracking**: See which card you're on and how many remain

## Setup

### Prerequisites

- Xcode 15.0 or later
- iOS 14.0 or later
- Anthropic API key for AI description generation

### Installation

1. Clone the repository
2. Open `BurnedNotes.xcodeproj` in Xcode
3. Set your Anthropic API key as an environment variable:
   ```bash
   export ANTHROPIC_API_KEY="your-api-key-here"
   ```

4. Configure the app in Xcode:
   - Select the project in Xcode
   - Go to Build Settings
   - Search for "User-Defined"
   - Add `ANTHROPIC_API_KEY` with your API key value

5. Run on a simulator or device

## How to Use

1. **Launch the app** - It will request permission to access your reminders/notes
2. **Grant permissions** - Allow the app to access your notes
3. **Review cards** - Each card shows:
   - Note title
   - Note preview (first 3 lines)
   - AI-generated summary (less than 5 sentences)
4. **Swipe or tap**:
   - **Swipe right / Tap "Keep"**: Keep the note and move to the next
   - **Swipe left / Tap "Delete"**: Delete the note and move to the next
5. **Finish**: When you've reviewed all notes, tap "Load More Notes" to fetch fresh ones

## Architecture

- **Models**: `Note`, `CardStack` - Data structures for notes and card management
- **Services**:
  - `NotesService`: Handles iOS reminders/notes access using EventKit
  - `AIService`: Calls Claude API to generate descriptions
- **Views**:
  - `NoteCardView`: Individual swipeable card
  - `CardStackView`: Card stack container with controls
  - `ContentView`: Main app entry point

## API Integration

The app uses the Anthropic Claude API to generate AI descriptions. Make sure to:

1. Get an API key from [Anthropic](https://console.anthropic.com)
2. Add `ANTHROPIC_API_KEY` to your Xcode environment
3. Ensure the app has network access

## Permissions

The app requires:
- **Reminders Access**: To read and delete your notes/reminders
- **Network**: To communicate with the Claude API

## Troubleshooting

- **No notes appearing**: Make sure you have reminders/notes saved in iOS and have granted permissions
- **AI descriptions not generating**: Check that your API key is set and valid
- **Crash on swipe**: Ensure you're running on iOS 14 or later

## Future Enhancements

- Support for other note apps (Apple Notes via iCloud)
- Undo functionality
- Custom note filtering/sorting
- Batch operations
- Offline mode with local caching

## License

MIT License
