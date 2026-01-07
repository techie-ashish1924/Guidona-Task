# Guidona-Task

# 📦 Flutter Paginated Product List

A Flutter application demonstrating **Clean Architecture**, **Riverpod state management**, **pagination**, **offline caching**, and **robust UI state handling**.  
This project was built as part of a technical assignment to showcase scalable architecture, clean code, and performance-aware design.

---

## ✨ Features

- 📜 Paginated Product List using `ListView.builder`
- 🔄 Pull-to-Refresh
- 🔍 Search with debounce
- 📡 Offline Support with Local Cache
- ⚡ State Management with Riverpod (StateNotifier)
- 🧩 Clean Architecture (Presentation → Domain → Data)
- 🖥️ UI State Handling:
  - Loading
  - Success
  - Empty
  - Error
  - Offline

---

## 🏗 Architecture Overview

This project follows **Clean Architecture** with an **MVVM-style separation**:

```
UI (Widgets)
   ↓
ViewModel (StateNotifier / Riverpod)
   ↓
Repository
   ↓
Data Sources (Remote / Local)
```

### Why This Architecture?

- Separation of Concerns: UI, business logic, and data handling are independent.
- Testability: Each layer can be mocked and tested independently.
- Scalability: Easy to extend features or replace APIs/storage later.

---

## 📂 Folder Structure

```
lib/
│
├── core/
│   └── network/
│       └── network_info.dart
│
├── data/
│   ├── datasources/
│   │   ├── remote_data_source.dart
│   │   └── local_data_source.dart
│   │
│   └── repositories/
│       └── product_repository_impl.dart
│
├── domain/
│   └── entities/
│       └── product.dart
│
├── presentation/
│   ├── pages/
│   │   └── product_list_page.dart
│   │
│   └── providers/
│       └── product_provider.dart
│
└── main.dart
```

---

## 🔍 Layer Explanation

### `domain/`
Contains **pure business models**.
- `Product` entity with no Flutter, API, or storage dependency.

### `data/`
Handles all **data operations**.
- `remote_data_source.dart`: Fetches paginated data from API.
- `local_data_source.dart`: Caches and retrieves data locally.
- `product_repository_impl.dart`: Decides whether to load from API or cache.

### `core/`
Contains reusable utilities.
- `network_info.dart`: Checks internet connectivity.

### `presentation/`
Handles **UI and State Management**.
- `product_list_page.dart`: UI widgets.
- `product_provider.dart`: ViewModel using Riverpod `StateNotifier`.

---

## 🔁 Pagination Implementation

- Pagination is **page-based** (`page` & `limit`).
- Additional data is loaded when the user scrolls near the bottom.
- Duplicate API calls are prevented using a **loading guard**.

### Key Rules

- Page number is incremented **only after a successful API call**.
- Parallel calls are blocked while a request is in progress.
- New data is appended to the existing list.

---

## 📡 Offline Caching Strategy

- When **online**:
  - Data is fetched from the remote API.
  - The **merged product list** is cached locally.
- When **offline or an error occurs**:
  - Cached data is loaded and **replaces the current list**.
  - Pagination is disabled in offline mode to avoid duplication.

### Golden Rule

> **API data is paginated and appended. Cached data is treated as a full snapshot and always replaces the list.**

---

## 🎯 State Management

State is managed using **Riverpod + StateNotifier**.

### ProductStatus

```dart
enum ProductStatus { loading, success, empty, error, offline }
```

### UI Behavior

| State   | UI Behavior            |
|--------|-------------------------|
| loading | Shows loader            |
| success | Displays product list   |
| empty   | Shows empty message     |
| error   | Displays error message  |
| offline | Shows cached data       |

---

## 🚀 Getting Started

### Prerequisites

- Flutter (stable channel)
- Dart SDK

### Installation

```bash
flutter pub get
flutter run
```

---

## 🧪 Performance Considerations

- `ListView.builder` ensures lazy widget creation.
- Pagination prevents loading large datasets at once.
- Local caching reduces unnecessary network calls.
- Only required widgets rebuild based on state changes.

---

## 🧠 Interview Summary

> “This project uses Clean Architecture with Riverpod for state management.  
> The UI interacts with a ViewModel that handles pagination, caching, and error states.  
> The repository abstracts data sources, enabling seamless switching between remote API and local cache.  
> Offline mode loads cached data safely without duplication, and UI states are explicitly managed for clarity.”

---

## 🔮 Future Improvements

- Add unit and widget tests
- Implement background sync for cached data
- Improve search with advanced filtering
- Use cursor-based pagination for large datasets

---

## 📬 Author

**Ashish Sengar**  
Flutter Developer  

---

⭐ If you like this project, feel free to star the repository!
