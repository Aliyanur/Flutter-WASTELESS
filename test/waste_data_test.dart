import 'package:flutter_test/flutter_test.dart';
import 'package:wasteless/shared/models/waste_data.dart';

void main() {
  test('waste records round-trip through JSON and calculate action points', () {
    final record = WasteRecord(
      id: 'record-1',
      name: 'Glass jar',
      category: 'Glass',
      action: 'Reuse',
      date: DateTime.utc(2026, 12, 20),
    );
    final decoded = WasteData.decode(WasteData(records: [record]).encode());

    expect(decoded.records.single.name, 'Glass jar');
    expect(decoded.records.single.points, 15);
    expect(decoded.points, 15);
  });

  test('Eco Points combine actions and challenge rewards', () {
    final data = WasteData(
      records: [
        WasteRecord(
          id: '1',
          name: 'Bottle',
          category: 'Plastic',
          action: 'Recycle',
          date: DateTime.utc(2026, 12, 20),
        ),
      ],
      rewards: {'daily-2026-12-20': 20},
    );

    expect(data.points, 30);
  });
}
