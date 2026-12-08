import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:al_ola_pharmacy/main.dart';
import 'package:al_ola_pharmacy/features/auth.dart';
import 'package:al_ola_pharmacy/features/commerce.dart';

void main(){
  final order=DemoOrder('DEMO-1','عنوان اختبار','الدفع عند الاستلام',{0:1},12);
  final routes=<String,Object?>{
    '/':null,'/onboarding':null,'/login':null,'/register':null,'/reset':null,
    '/otp':const OtpArgs('example@example.com',true,false),'/categories':null,
    '/search':null,'/product':0,'/showcase':null,'/out_of_stock':null,
    '/prescription':null,'/prescription_review':null,'/cart':null,'/address':null,
    '/checkout':null,'/add_card':null,'/payment_failed':null,'/orders':null,
    '/tracking':order,'/order_detail':order,'/complaint':null,'/consult':null,
    '/specialists':null,'/chat':null,'/call':null,'/account':null,'/edit_profile':null,
    '/reminders':null,'/notifications':null,'/help':null,'/offline':null,'/favorites':null,
  };
  for(final e in routes.entries){
    testWidgets('Route ${e.key} builds at 390×884', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.binding.setSurfaceSize(const Size(390,884));
      addTearDown(()=>tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const PharmacyApp(initialRoute:'/home'));
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull,reason:'Home screen must build');
      final nav=tester.state<NavigatorState>(find.byType(Navigator).first);
      nav.pushNamed(e.key,arguments:e.value);
      await tester.pumpAndSettle();
      expect(tester.takeException(),isNull,reason:e.key);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  }
  testWidgets('All three onboarding pages can be reached',(tester)async{
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(390,884));
    addTearDown(()=>tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const PharmacyApp(initialRoute:'/home'));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed('/onboarding');
    await tester.pumpAndSettle();
    expect(find.text('دواؤك، حتى بابك'),findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('روشتتك، بخطوة واحدة'),findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('اسأل صيدلانياً بثقة'),findsOneWidget);
    expect(tester.takeException(),isNull);
  });
}
