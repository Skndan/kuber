import 'package:drift/drift.dart';

import '../db.dart';
import '../tables/task.dart';

part 'task_dao.g.dart';

/// Created by Balaji Malathi on 4/19/2025 at 12:14.
@DriftAccessor(tables: [Task])
class TaskDao extends DatabaseAccessor<AppDatabase> with _$TaskDaoMixin {
  TaskDao(super.db);

  Future<int> insertTask(TaskCompanion newTask) => into(task).insert(newTask);
  Future<List<TaskData>> getAllTasks() => select(task).get();
  Stream<List<TaskData>> watchAllTasks() => select(task).watch();
  Future deleteTask(int id) => (delete(task)..where((t) => t.id.equals(id))).go();
}
