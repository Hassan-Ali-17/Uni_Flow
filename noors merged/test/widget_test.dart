import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniflow/core/services/hive_service.dart';
import 'package:uniflow/main.dart';

void main() {
  testWidgets('UniFlow app smoke test', (WidgetTester tester) async {
    await HiveService.init();
    await tester.pumpWidget(
      const ProviderScope(child: UniFlowApp()),
    );
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
