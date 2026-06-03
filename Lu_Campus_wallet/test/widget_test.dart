import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lu_campus_wallet/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LuCampusWalletApp());

    expect(find.text('LU Campus Wallet'), findsOneWidget);
  });
}
