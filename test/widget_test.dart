import 'package:build_reports/app.dart';
import 'package:build_reports/core/constants/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('التطبيق يبدأ بالعربية واتجاه RTL', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: BuildReportsApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.appTitle), findsOneWidget);

    final direction = Directionality.of(
      tester.element(find.text(AppStrings.appTitle)),
    );
    expect(direction, TextDirection.rtl);
  });
}
