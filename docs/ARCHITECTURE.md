# Kidii Mobile – Architecture

Use the feature-based architecture. Each feature owns its data, Cubit state, and presentation. Use `flutter_bloc` for state management and inject repositories/services at the app boundary. Screens must not call Dio directly.
