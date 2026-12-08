import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'features/onboarding.dart';
import 'features/auth.dart';
import 'features/store.dart';
import 'features/premium_store.dart';
import 'features/commerce.dart';
import 'features/local_services.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/live/live_app.dart';

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 const live=bool.fromEnvironment('AL_OLA_LIVE');
 if(live || kReleaseMode){
   const url=String.fromEnvironment('SUPABASE_URL');
   const key=String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
   if(!live || !url.startsWith('https://') || key.isEmpty){runApp(const LiveUnavailable());return;}
   try{await Supabase.initialize(url:url,publishableKey:key);runApp(LiveApp(client:Supabase.instance.client));}catch(_){runApp(const LiveUnavailable());}
   return;
 }
 final prefs=await SharedPreferences.getInstance();
 runApp(PharmacyApp(prefs:prefs));
}
class PharmacyApp extends StatefulWidget {
 final SharedPreferences? prefs;final String initialRoute;final Object? initialArguments;
 const PharmacyApp({super.key,this.prefs,this.initialRoute='/',this.initialArguments});
 @override State<PharmacyApp> createState()=>_PharmacyAppState();
}
class _PharmacyAppState extends State<PharmacyApp>{
 final store=StoreState();final flow=CommerceState();final services=LocalServices();int orderCount=0;
 void syncOrderNotices(){if(flow.orders.length>orderCount){services.notifyLocal('تم إنشاء طلب تجريبي #${flow.orders.first.id}');}orderCount=flow.orders.length;}
 @override void initState(){super.initState();flow.addListener(syncOrderNotices);final p=widget.prefs;if(p!=null){try{final saved=jsonDecode(p.getString('cart_v3')??'{}') as Map;for(final e in saved.entries){final i=int.tryParse('${e.key}');final qty=e.value;if(i!=null&&i>=0&&i<products.length&&products[i].canAdd&&qty is int&&qty>0)store.quantities[i]=qty.clamp(1,99).toInt();}}catch(_){}for(final id in p.getStringList('favorites_v3')??[]){final i=int.tryParse(id);if(i!=null&&i>=0&&i<products.length)store.favorites.add(i);}for(final id in p.getStringList('stock_alerts_v3')??[]){final i=int.tryParse(id);if(i!=null&&i>=0&&i<products.length&&!products[i].available)store.stockAlerts.add(i);}store.addListener(persistStore);}}
 void persistStore(){final p=widget.prefs;if(p==null)return;p.setString('cart_v3',jsonEncode(store.quantities.map((k,v)=>MapEntry('$k',v))));p.setStringList('favorites_v3',store.favorites.map((i)=>'$i').toList());p.setStringList('stock_alerts_v3',store.stockAlerts.map((i)=>'$i').toList());}
 @override void dispose(){store.removeListener(persistStore);store.dispose();flow.removeListener(syncOrderNotices);flow.dispose();services.dispose();super.dispose();}
 Map<String,WidgetBuilder> get staticRoutes => {
 '/':(_)=>const SplashPage(),'/onboarding':(_)=>const OnboardingPage(),'/login':(_)=>const AuthPage(mode:'login'),'/register':(_)=>const AuthPage(mode:'register'),'/reset':(_)=>const AuthPage(mode:'reset'),'/home':(_)=>HomePage(store:store),'/cart':(_)=>CartFlow(store:store,flow:flow),'/categories':(_)=>CategoriesPage(store:store),'/address':(_)=>AddressFlow(flow:flow),'/checkout':(_)=>CheckoutFlow(store:store,flow:flow),'/add_card':(_)=>const CardPreview(),'/payment_failed':(_)=>PaymentFailed(flow:flow),'/orders':(_)=>OrdersPage(flow:flow),'/out_of_stock':(_)=>OutOfStockPage(store:store),'/showcase':(_)=>ProductPage(store:store,index:0,showcase:true),'/favorites':(_)=>SearchPage(store:store,favorites:true),for(final mode in ['prescription','prescription_review','account','edit_profile','consult','specialists','chat','call','reminders','notifications','help','offline','complaint'])'/$mode':(_)=>ServicesPage(mode:mode,services:services)};
 Route<dynamic> resolveRoute(RouteSettings settings) {
 final builder=staticRoutes[settings.name];
 if(builder!=null)return MaterialPageRoute(settings:settings,builder:builder);
 final args=settings.arguments;Widget? page;switch(settings.name){case '/search':page=SearchPage(store:store,category:args is int?args:null);break;case '/otp':if(args is OtpArgs)page=OtpPage(args:args);break;case '/product':if(args is int&&args>=0&&args<products.length)page=ProductPage(store:store,index:args);break;case '/tracking':if(args is DemoOrder)page=TrackingPage(order:args);break;case '/order_detail':if(args is DemoOrder)page=OrderDetail(order:args,store:store);break;}if(page==null)return MaterialPageRoute(settings:settings,builder:(_)=>Scaffold(body:Center(child:Text('المسار غير متاح: ${settings.name}'))));
 final target=page;return MaterialPageRoute(settings:settings,builder:(_)=>target);
 }
 @override Widget build(BuildContext context)=>MaterialApp(title:'صيدلية العلا',debugShowCheckedModeBanner:false,theme:pharmacyTheme(),locale:const Locale('ar'),supportedLocales:const [Locale('ar')],localizationsDelegates:GlobalMaterialLocalizations.delegates,initialRoute:widget.initialRoute,onGenerateInitialRoutes:(name)=>[resolveRoute(RouteSettings(name:name,arguments:widget.initialArguments))],onGenerateRoute:resolveRoute);
}
