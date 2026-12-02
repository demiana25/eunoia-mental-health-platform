import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:eunoia/app.dart';
import 'package:eunoia/data/eunoia_store.dart';
import 'package:eunoia/screens/home_tab.dart';
import 'package:eunoia/screens/profile_screen.dart';
import 'package:eunoia/screens/safety_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await EunoiaStore.instance.clear();
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EunoiaApp());
  });

  testWidgets(
      'Registration populates name in HomeTab/Profile, phone in SafetyScreen, and Profile password dialog opens on tap',
      (WidgetTester tester) async {
    final store = EunoiaStore.instance;
    await store.activateAccount(
      'sara@example.com',
      accountName: 'سارة',
      preferredName: 'سوسو',
      emergencyPhone: '+201001234567',
    );
    await store.applyRegistration(
      preferredName: 'سوسو',
      phone: '+201001234567',
    );

    expect(store.name, 'سوسو');
    expect(store.safety['people'], '+201001234567');

    // HomeTab shows greeting with preferred name
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeTab(onSelect: (_) {}, onListenOnly: () {}),
        ),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data == 'صباح الخير يا سوسو' || w.data == 'مساء الخير يا سوسو'),
      ),
      findsOneWidget,
    );

    // ProfileScreen shows preferred name, lets user edit it, and has a button to open password dialog
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProfileScreen()),
      ),
    );
    await tester.pump();
    expect(find.text('أهلًا بيك، سوسو'), findsOneWidget);
    final profilePhoneField = find.byType(TextField).at(1);
    expect(
      tester.widget<TextField>(profilePhoneField).controller?.text,
      '+201001234567',
    );
    expect(find.text('كلمة المرور الحالية'), findsNothing);

    await tester.drag(find.byType(ListView), const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تغيير كلمة المرور'));
    await tester.pumpAndSettle();
    expect(find.text('كلمة المرور الحالية'), findsOneWidget);
    expect(find.text('كلمة المرور الجديدة'), findsOneWidget);
    expect(find.text('تأكيد كلمة المرور الجديدة'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('كلمة المرور الحالية'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'سارة');
    await tester.enterText(profilePhoneField, '+201088888888');
    await tester.ensureVisible(find.text('احفظ التعديلات'));
    await tester.tap(find.text('احفظ التعديلات'));
    await tester.pumpAndSettle();
    expect(store.name, 'سارة');
    expect(store.contact, '+201088888888');
    expect(store.safety['people'], '+201088888888');

    // SafetyScreen shows emergency phone in trusted people and lets user edit it
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SafetyScreen()),
      ),
    );
    await tester.pump();
    final phoneField = find.widgetWithText(TextField, '+201088888888');
    expect(phoneField, findsOneWidget);
    await tester.ensureVisible(phoneField);
    await tester.enterText(phoneField, '+201099999999');
    await tester.ensureVisible(find.text('احفظ الخطة'));
    await tester.tap(find.text('احفظ الخطة'));
    await tester.pumpAndSettle();
    expect(store.safety['people'], '+201099999999');
  });

  test('syncFromBackend fills missing name and emergency phone', () async {
    final store = EunoiaStore.instance;
    await store.activateAccount('mariam@example.com');
    expect(store.name, 'mariam');
    expect(store.safety['people'], isNull);

    await store.syncFromBackend(
      {
        'name': 'مريم',
        'email': 'mariam@example.com',
        'emergencyPhone': '+201012345678',
      },
      email: 'mariam@example.com',
    );

    expect(store.name, 'مريم');
    expect(store.safety['people'], '+201012345678');
  });
}
