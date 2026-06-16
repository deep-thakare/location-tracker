import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:location_tracker/data/models/location_record.dart';
import 'package:location_tracker/presentation/widgets/location_detail_sheet.dart';

void main() {
  testWidgets('detail sheet shows every location field', (tester) async {
    final record = LocationRecord(
      latitude: 19.076000,
      longitude: 72.877700,
      timestamp: DateTime(2026, 6, 16, 10, 30, 0),
      accuracy: 12.5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showLocationDetail(ctx, record, 0),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // All four stored fields are shown, clearly labelled.
    expect(find.text('Latitude'), findsOneWidget);
    expect(find.text('19.076000'), findsOneWidget);
    expect(find.text('Longitude'), findsOneWidget);
    expect(find.text('72.877700'), findsOneWidget);
    expect(find.text('Accuracy'), findsOneWidget);
    expect(find.text('± 12.5 m'), findsOneWidget);
    expect(find.text('Date'), findsOneWidget);
    expect(find.text('Time'), findsOneWidget);

    // Helpful actions and the point number.
    expect(find.text('Point #1'), findsOneWidget);
    expect(find.text('Open in Maps'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
  });
}
