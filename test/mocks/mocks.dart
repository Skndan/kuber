// Common mocks for all tests
import 'package:mockito/annotations.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/core/navigation/router_service.dart';
import 'package:kuber/product/db/db.dart';

// Generate mocks for commonly used services
@GenerateMocks([
  LocalManager,
  RouterService,
  DatabaseService,
])
void main() {}