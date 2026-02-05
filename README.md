# SONG2ART 🎨🎵

**SONG2ART** is a modern iOS application built with **SwiftUI** that bridges the gap between music and visual arts. The app allows users to search for their favorite songs, analyze the sentiment of the lyrics, and use AI to generate unique artwork based on specific keywords from the song.

## 🚀 Features

- **Music Discovery:** Search for songs and artists globally using the **Genius API**.
- **Lyrics Integration:** Automatically fetches lyrics via **Lyrics.ovh API**.
- **Sentiment Analysis:** Real-time analysis of the emotional tone of lyrics using the **MeaningCloud NLP API** (providing score, agreement, and confidence metrics).
- **AI Image Generation:** Transforms selected lyric keywords into high-quality 1024x1024 artwork using the **Pollinations AI** engine.
- **Native Audio Features:** Includes a built-in player using `AVFoundation` and a document picker for importing local audio files.
- **User Experience:** Featuring a native iOS Tutorial system, Dark Mode support, and seamless Photo Library integration for saving artworks.

## 🛠 Technical Stack

- **Language:** Swift 5.10+
- **UI Framework:** SwiftUI
- **Architecture:** MVVM (Model-View-ViewModel)
- **Concurrency:** Swift Concurrency (Async/Await) for all network requests.
- **Networking:** URLSession with RESTful API integration.
- **Libraries/Frameworks:** - `AVFoundation` (Audio Playback)
  - `MusicKit` (Infrastructure)
  - `SwiftSoup` (HTML Parsing)
  - `Photos` (Gallery Integration)

## 🏗 Architecture & Design Patterns

- **MVVM Pattern:** Strict separation of UI logic and business logic. The `HomeViewModel` handles state management and API orchestration.
- **Reactive UI:** Uses `@StateObject`, `@Published`, and `@ObservedObject` for real-time UI updates.
- **UIKit Interoperability:** Implements `UIViewControllerRepresentable` to bring `UIDocumentPicker` and `UIActivityViewController` (Share Sheet) into the SwiftUI lifecycle.
- **Modular Views:** Clean project structure with dedicated folders for Models, ViewModels, and Views.

## 📸 Usage

1. **Search:** Enter a song or artist in the search bar.
2. **Select:** Pick a song to load its lyrics.
3. **Analyze:** Use the AI Sentiment button to understand the mood of the song.
4. **Choose:** Select up to 5 keywords from the lyrics.
5. **Generate:** Watch the AI transform your words into a custom artwork.
6. **Save/Share:** Export the result directly to your Photo Library or share it with friends.

## 📝 Prerequisites

- Xcode 15.0+
- iOS 16.0+
- API Keys for Genius and MeaningCloud (already configured in the project for demo purposes).

---
*Developed by **Antonio Gredičak Iviček** as part of a deep dive into iOS development and AI integration.*