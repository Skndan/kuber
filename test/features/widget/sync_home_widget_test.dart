import 'package:flutter_test/flutter_test.dart';
import 'package:kuber/core/cache/local_manager.dart';
import 'package:kuber/features/widget/data/prefs_widget_shortcut_repository.dart';
import 'package:kuber/features/widget/domain/home_widget_publisher.dart';
import 'package:kuber/features/widget/domain/sync_home_widget_use_case.dart';
import 'package:kuber/features/widget/domain/widget_shortcut.dart';
import 'package:kuber/product/db/schema/category.schema.dart';

import '../../support/fixture.dart';

class FakeHomeWidgetPublisher implements HomeWidgetPublisher {
  final data = <String, String>{};
  var updates = 0;

  @override
  Future<void> save(String key, String value) async => data[key] = value;

  @override
  Future<void> update() async => updates++;

  @override
  Future<WidgetPlacement> placement() async => WidgetPlacement.manual;

  @override
  Future<void> addToHome() async {}
}

void main() {
  late Fixture f;
  late PrefsWidgetShortcutRepository shortcuts;
  late FakeHomeWidgetPublisher publisher;
  late SyncHomeWidgetUseCase sync;

  setUp(() async {
    f = await Fixture.create();
    await f.session.markLoggedIn();
    shortcuts = PrefsWidgetShortcutRepository(LocalManager.instance);
    publisher = FakeHomeWidgetPublisher();
    sync = SyncHomeWidgetUseCase(
      shortcuts: shortcuts,
      categories: f.categories,
      session: f.session,
      publisher: publisher,
    );
  });

  WidgetShortcut shortcut(String id, String label, int rupees) =>
      WidgetShortcut.validated(
        id: id,
        label: label,
        amount: rs(rupees),
        categoryId: 'food',
        accountId: 'cash',
      );

  test('two shortcuts publish count 2 and hide unused slots', () async {
    await shortcuts.save([
      shortcut('s0', 'Tea', 15),
      shortcut('s1', 'Bus', 20),
    ]);

    await sync();

    expect(publisher.data['ready'], '1');
    expect(publisher.data['count'], '2');
    expect(publisher.data['slot0_id'], 's0');
    expect(publisher.data['slot0_label'], 'Tea');
    expect(publisher.data['slot0_amount'], '₹15');
    expect(publisher.data['slot1_id'], 's1');
    expect(publisher.data['slot1_label'], 'Bus');
    expect(publisher.data['slot1_amount'], '₹20');
    expect(publisher.data['slot2_id'], '');
    expect(publisher.data['slot3_id'], '');
    expect(publisher.updates, 1);
  });

  test('logged out publishes ready 0', () async {
    await f.session.clear();
    await shortcuts.save([shortcut('s0', 'Tea', 15)]);

    await sync();

    expect(publisher.data['ready'], '0');
    expect(publisher.data['empty'], 'Finish setup in Kuber');
  });

  test('no shortcuts asks the user to add some', () async {
    await sync();
    expect(publisher.data['count'], '0');
    expect(publisher.data['empty'], 'Add your first shortcut');
  });

  test('tiles carry the emoji and color of their category', () async {
    final food =
        Category()
          ..name = 'Food'
          ..icon = '🍵'
          ..color = 0xFFF44336
          ..type = CategoryType.debit;
    await f.categories.save(food, userId: f.userId);
    await shortcuts.save([
      WidgetShortcut.validated(
        id: 's0',
        label: 'Tea',
        amount: rs(15),
        categoryId: food.id,
        accountId: 'cash',
      ),
      shortcut('s1', 'Bus', 20),
    ]);

    await sync();

    expect(publisher.data['slot0_emoji'], '🍵');
    expect(publisher.data['slot0_color'], '${0xFFF44336}');
    expect(publisher.data['slot1_emoji'], '');
    expect(publisher.data['slot1_color'], '');
  });

  test('status is published when given', () async {
    await shortcuts.save([shortcut('s0', 'Tea', 15)]);
    await sync(status: 'Saved Tea ₹15');
    expect(publisher.data['status'], 'Saved Tea ₹15');
  });
}
