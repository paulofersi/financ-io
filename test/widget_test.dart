import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:financ_io/core/constants/app_constants.dart';
import 'package:financ_io/presentation/auth/screens/splash_screen.dart';

void main() {
  testWidgets('SplashScreen renders app name', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Controle financeiro premium'), findsOneWidget);
  });
}
