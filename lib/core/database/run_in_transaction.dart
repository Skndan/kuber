/// Runs [action] atomically. Nested calls join the active transaction.
typedef RunInTransaction = Future<T> Function<T>(Future<T> Function() action);
