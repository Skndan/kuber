import 'package:isar/isar.dart';

import 'account.schema.dart';
import 'budget.schema.dart';
import 'category.schema.dart';

part 'user.schema.g.dart';

/// Created by Balaji Malathi on 5/1/2025 at 12:19.
@Collection()
class User {

  Id id = Isar.autoIncrement; // Matches Supabase ID

  String? suid;

  @Index(unique: true)
  String? email;

  String? name;

  String? avatarUrl;

  String? currency;

  @Index()
  String? deviceId;

  String? authProvider;
  String? personaType;

  List<String>? dashboardWidgets;
  List<String>? bottomNavMenus;
  List<String>? overflowMenus;

  @Index()
  bool isSynced = false;

  bool isAnonymous = true;

  bool isPaid = false;

  DateTime createdAt = DateTime.now();

  DateTime? updatedAt;

  // Backlinks for relations
  @Backlink(to: 'user')
  final accounts = IsarLinks<Account>();

  @Backlink(to: 'user')
  final budgets = IsarLinks<Budget>();

  @Backlink(to: 'user')
  final categories = IsarLinks<Category>();


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'deviceId': deviceId,
      'authProvider': authProvider,
      'personaType': personaType,
      'dashboardWidgets': dashboardWidgets,
      'bottomNavMenus': bottomNavMenus,
      'overflowMenus': overflowMenus,
      'isSynced': isSynced,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static User fromJson(Map<String, dynamic> json) {
    return User()
      ..id = json['id']
      ..email = json['email']
      ..name = json['name']
      ..deviceId = json['deviceId']
      ..authProvider = json['authProvider']
      ..personaType = json['personaType']
      ..dashboardWidgets = List<String>.from(json['dashboardWidgets'] ?? [])
      ..bottomNavMenus = List<String>.from(json['bottomNavMenus'] ?? [])
      ..overflowMenus = List<String>.from(json['overflowMenus'] ?? [])
      ..isSynced = json['isSynced'] ?? false
      ..createdAt = DateTime.parse(json['createdAt'])
      ..updatedAt = json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null;
  }
}
