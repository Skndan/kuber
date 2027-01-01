/// Whether the widget is on the phone's home screen, and how to put it there.
enum WidgetPlacement {
  /// Already on the home screen.
  added,

  /// The launcher can add it from inside the app.
  canAdd,

  /// Only the launcher's own widget list can add it.
  manual,
}

/// Writes display data to the home-screen widget and asks it to redraw.
abstract interface class HomeWidgetPublisher {
  Future<void> save(String key, String value);

  Future<void> update();

  Future<WidgetPlacement> placement();

  /// Opens the launcher's prompt to add the widget.
  Future<void> addToHome();
}
