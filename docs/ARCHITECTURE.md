# Kidii Mobile – Architecture

Use the feature-based architecture. Each feature owns its data, Cubit state, and presentation. Use `flutter_bloc` for state management and inject repositories/services at the app boundary. Screens must not call Dio directly.

`AppPreferences` stores the selected child ID, notification preference, last successful child-data sync timestamp, and whether the welcome screen has been seen. `ChildrenCubit` restores the selected child after loading children, and `LastSyncCubit` records successful non-demo refreshes and considers data stale after ten minutes. The system notification permission remains separate from the app notification toggle.

`LocalDatabase` uses sqflite for native platforms and the SQLite/WASM adapter for web. Child records are refreshed from the API and cached for offline fallback; a successful empty response is cached as an empty list. The last-sync time is updated only after an API refresh, not an offline cache read. Food restrictions and per-child demo-alert read-state are stored locally. Existing food restrictions are migrated from secure storage before it is cleared. Signing out clears cached children, alert read-state, and the last-sync time but keeps food restrictions; app preferences and authentication tokens remain in their existing stores. The SQLite database is stored in app-private storage and is not encrypted.
