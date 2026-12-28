import 'package:algo_tailor/features/inventory/data/repositories/api_inventory_repository.dart';
import 'package:algo_tailor/features/inventory/domain/entities/inventory_group.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the attribute names the API returns', () {
    final group = inventoryGroupFromApi({
      'groupId': 4,
      'groupName': 'Linings',
      'parentGroupId': 1,
    });

    expect(group.id, 4);
    expect(group.name, 'Linings');
    expect(group.parent?.id, 1);
  });

  test('reads column names and an empty parent', () {
    final group = inventoryGroupFromApi({
      'group_id': 2,
      'group_name': 'Buttons',
      'parent_group_id': null,
    });

    expect(group.id, 2);
    expect(group.name, 'Buttons');
    expect(group.parent, isNull);
  });

  test('sends the name and parent, including no parent', () {
    expect(
      inventoryGroupToApi(
        const InventoryGroup(name: 'Linings', parent: InventoryGroup(id: 1)),
      ),
      {'group_name': 'Linings', 'parent_group_id': 1},
    );
    expect(inventoryGroupToApi(const InventoryGroup(name: 'Buttons')), {
      'group_name': 'Buttons',
      'parent_group_id': null,
    });
  });
}
