import 'package:kuber/core/ids/new_id.dart';

class User {
  String id = newId();
  String? suid;
  String? email;
  String? name;
  String? avatarUrl;
  String? currency;
  String? deviceId;
  String? authProvider;
  String? personaType;
  List<String>? dashboardWidgets;
  List<String>? bottomNavMenus;
  List<String>? overflowMenus;
  bool isAnonymous = true;
  bool isPaid = false;
  DateTime createdAt = DateTime.now();
  DateTime? updatedAt;
}
