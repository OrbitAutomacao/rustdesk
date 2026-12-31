import 'package:flutter/material.dart';
import 'package:flutter_hbb/common/widgets/orbit_group_form.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the form picks an existing group or takes a new name',
      (tester) async {
    int? selected;
    final name = TextEditingController();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: OrbitGroupForm(
          groups: const [OrbitDeviceGroup(7, 'Mercados')],
          selected: null,
          onSelected: (id) => selected = id,
          nameController: name,
        ),
      ),
    ));
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mercados').last);
    await tester.pumpAndSettle();
    expect(selected, 7);
    await tester.enterText(find.byType(TextField), 'Farmácias');
    expect(name.text, 'Farmácias');
  });

  test('group names match without case and the machine by its whole ID', () {
    const groups = [OrbitDeviceGroup(7, 'Mercados')];
    expect(groups.named(' mercados ')?.id, 7);
    expect(groups.named('Farmácias'), null);
    final list = [
      {'id': '1234', 'row_id': 1},
      {'id': '123', 'row_id': 2},
    ];
    expect(orbitPeer(list, '123')?['row_id'], 2);
    expect(orbitPeer(list, '12'), null);
    expect(orbitPeer(null, '123'), null);
  });
}
