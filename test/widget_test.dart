import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:planlama/main.dart';

void main() {
  testWidgets('Task planner app starts correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TaskPlannerApp());

    // Wait for the app to initialize
    await tester.pumpAndSettle();

    // Verify that the app title is present
    expect(find.text('🎯 Akıllı Planlayıcı'), findsOneWidget);
    
    // Verify that the floating action button is present
    expect(find.byIcon(Icons.add), findsOneWidget);
    
    // Verify that navigation bar is present
    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text('Görevler'), findsOneWidget);
    expect(find.text('Takvim'), findsOneWidget);
    expect(find.text('İstatistik'), findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);
  });

  testWidgets('Add new task dialog opens', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TaskPlannerApp());
    await tester.pumpAndSettle();

    // Tap the floating action button
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    // Verify that the add task dialog opened
    expect(find.text('🎯 Yeni Görev Ekle'), findsOneWidget);
    expect(find.text('Görev Başlığı *'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Öncelik'), findsOneWidget);
  });

  testWidgets('Navigation between pages works', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TaskPlannerApp());
    await tester.pumpAndSettle();

    // Navigate to Tasks page
    await tester.tap(find.text('Görevler'));
    await tester.pumpAndSettle();

    // Verify we're on the tasks page
    expect(find.text('📝 Tüm Görevler'), findsOneWidget);

    // Navigate to Calendar page
    await tester.tap(find.text('Takvim'));
    await tester.pumpAndSettle();

    // Verify we're on the calendar page
    expect(find.text('📅 Takvim Görünümü'), findsOneWidget);

    // Navigate to Stats page
    await tester.tap(find.text('İstatistik'));
    await tester.pumpAndSettle();

    // Verify we're on the stats page
    expect(find.text('📊 İstatistikler'), findsOneWidget);

    // Navigate to Settings page
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    // Verify we're on the settings page
    expect(find.text('⚙️ Ayarlar'), findsOneWidget);
  });
}