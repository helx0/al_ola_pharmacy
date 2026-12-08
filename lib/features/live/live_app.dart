import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../core/premium_ui.dart';

String _money(int minor) => '${(minor / 100).toStringAsFixed(2)} ر.ي';
String _requestId() {
  final random = Random.secure();
  final b = List<int>.generate(16, (_) => random.nextInt(256));
  b[6] = (b[6] & 15) | 64;
  b[8] = (b[8] & 63) | 128;
  final h = b.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0,8)}-${h.substring(8,12)}-${h.substring(12,16)}-${h.substring(16,20)}-${h.substring(20)}';
}

class LiveUnavailable extends StatelessWidget {
  const LiveUnavailable({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: pharmacyTheme(), locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: const Scaffold(body: Center(child: Padding(padding: EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Logo(size: 100), SizedBox(height: 16),
        Text('الخدمة غير مهيأة. يرجى التواصل مع إدارة الصيدلية.', textAlign: TextAlign.center),
      ])))),
  );
}

class LiveApp extends StatelessWidget {
  final SupabaseClient client;
  const LiveApp({super.key, required this.client});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'صيدلية العلا', debugShowCheckedModeBanner: false,
    theme: pharmacyTheme(), locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final user = client.auth.currentUser;
        if (user == null || client.auth.currentSession == null) {
          return LiveAuth(client: client);
        }
        return LiveStore(key: ValueKey(user.id), client: client, user: user);
      },
    ),
  );
}

class LiveAuth extends StatefulWidget {
  final SupabaseClient client;
  const LiveAuth({super.key, required this.client});
  @override State<LiveAuth> createState() => _LiveAuthState();
}
class _LiveAuthState extends State<LiveAuth> {
  final email = TextEditingController(), token = TextEditingController();
  bool sent = false, busy = false;
  String? destination, error;
  @override void dispose() {email.dispose();token.dispose();super.dispose();}
  Future<void> submit() async {
    if (busy) return;
    final address = email.text.trim();
    if ((!sent && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address)) ||
        (sent && !RegExp(r'^\d{6,8}$').hasMatch(token.text.trim()))) {
      setState(() => error = sent ? 'تحقق من رمز البريد' : 'أدخل بريداً إلكترونياً صحيحاً');
      return;
    }
    setState(() {busy = true; error = null;});
    try {
      if (!sent) {
        await widget.client.auth.signInWithOtp(email: address, shouldCreateUser: true);
        if (mounted) setState(() {destination = address; sent = true;});
      } else {
        await widget.client.auth.verifyOTP(email: destination!, token: token.text.trim(), type: OtpType.email);
      }
    } catch (_) {
      if (mounted) setState(() => error = 'تعذر إتمام التحقق. تحقق من الاتصال والرمز، وحاول مجدداً.');
    } finally {if (mounted) setState(() => busy = false);}
  }
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.deep,
    body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Center(child: Logo(size: 100)), const SizedBox(height: 24),
          Text('صيدلية العلا', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Colors.white)),
          const SizedBox(height: 24),
          Surface(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(sent ? 'أدخل رمز التحقق' : 'مرحباً بك', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text(sent ? 'الرمز المرسل إلى ${destination!}' : 'سجل الدخول أو أنشئ حساباً آمناً باستخدام بريدك الإلكتروني.'),
            const SizedBox(height: 16),
            TextField(controller: sent ? token : email, enabled: !busy,
              keyboardType: sent ? TextInputType.number : TextInputType.emailAddress,
              textDirection: TextDirection.ltr, autocorrect: false,
              decoration: InputDecoration(labelText: sent ? 'رمز التحقق' : 'البريد الإلكتروني')),
            if (error != null) ...[const SizedBox(height: 12), Text(error!, style: const TextStyle(color: AppColors.error))],
            const SizedBox(height: 16),
            ActionButton(busy ? 'جارٍ التحقق…' : sent ? 'تأكيد الرمز' : 'إرسال رمز التحقق', onPressed: busy ? null : submit),
            if (sent) TextButton(onPressed: busy ? null : () => setState(() {sent = false; token.clear();error = null;}), child: const Text('تغيير البريد أو إعادة الإرسال')),
          ])),
        ],
      )),
    ))),
  );
}

class LiveProduct {
  final String id, name, description;
  final int price, stock;
  final bool rx;
  final String? image;
  LiveProduct(Map<String, dynamic> row)
    : id = row['id'] as String, name = row['name'] as String,
      description = row['description'] as String, price = (row['price_minor'] as num).toInt(),
      stock = row['stock'] as int, rx = row['requires_prescription'] as bool,
      image = row['image_url'] as String?;
}
class LiveStore extends StatefulWidget {
  final SupabaseClient client; final User user;
  const LiveStore({super.key, required this.client, required this.user});
  @override State<LiveStore> createState() => _LiveStoreState();
}
class _LiveStoreState extends State<LiveStore> {
  List<LiveProduct> products = [];
  List<Map<String,dynamic>> orders = [];
  final cart = <String,int>{};
  String search = '', requestId = _requestId();
  bool loading = true, placing = false, uncertain = false;
  int tab = 0;
  String? error;
  @override void initState() {super.initState(); refresh();}
  int get total => products.fold(0, (sum,p) => sum + p.price * (cart[p.id] ?? 0));
  Future<void> refresh() async {
    setState(() {loading = true;error = null;});
    try {
      final rows = await widget.client.from('products').select('id,name,description,price_minor,stock,requires_prescription,image_url').eq('active',true).order('name').limit(100);
      final history = await widget.client.from('orders').select('id,status,total_minor,created_at').order('created_at', ascending: false).limit(50);
      if (mounted) setState(() {products = rows.map((r) => LiveProduct(r)).toList();orders = history;});
    } catch (_) {if(mounted) setState(() => error = 'تعذر تحميل البيانات. تحقق من الاتصال وحاول مجدداً.');}
    finally {if(mounted) setState(() => loading = false);}
  }
  void change(LiveProduct p, int delta) {
    if (placing || uncertain || (delta > 0 && (p.rx || p.stock == 0))) return;
    final existing = cart[p.id] ?? 0;
    final n = delta < 0 ? max(0,existing + delta) : (existing + delta).clamp(0,min(p.stock,99)).toInt();
    setState(() {if(n == 0){cart.remove(p.id);}else{cart[p.id] = n;}requestId = _requestId();});
  }
  Future<void> place() async {
    if (placing || cart.isEmpty || loading) return;
    if (!uncertain && cart.keys.any((id) => !products.any((p) => p.id == id))) {
      setState(() => error = 'تغير الكتالوج. احذف الأصناف غير المتاحة قبل إتمام الطلب.'); return;
    }
    setState(() {placing = true;error = null;});
    try {
      final id = await widget.client.rpc('place_order', params: {
        'p_request_id': requestId,
        'p_items': cart.entries.map((e) => {'product_id':e.key,'quantity':e.value}).toList(),
        'p_expected_total_minor':total,
      });
      if (!mounted) return;
      setState(() {cart.clear();requestId = _requestId();uncertain = false;tab = 2;});
      notice(context, 'تم تسجيل الطلب رقم $id');
      await refresh();
    } on PostgrestException {
      if (mounted) setState(() {uncertain = false;error = 'لم يُقبل الطلب. تحقق من توفر المنتجات والسعر وتفعيل خدمة الاستلام.';});
    } catch (_) {
      if (mounted) setState(() {uncertain = true;error = 'تعذر تأكيد النتيجة. أعد المحاولة بنفس الطلب لتجنب التكرار.';});
    } finally {if(mounted) setState(() => placing = false);}
  }
  Widget product(LiveProduct p, {bool inCart = false}) => Surface(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Row(children: [
      SizedBox(width: 72, height: 72, child: p.image != null && p.image!.startsWith('https://') ?
        Image.network(p.image!, fit: BoxFit.contain,errorBuilder: (_,__,___) => const Icon(Icons.medication_outlined,color: AppColors.primary)) :
        const Icon(Icons.medication_outlined,color: AppColors.primary,size: 42)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
        Text(p.name,style: Theme.of(context).textTheme.titleMedium),
        Text(_money(p.price),style: const TextStyle(color: AppColors.primary,fontWeight: FontWeight.bold)),
        Text(p.rx ? 'يتطلب وصفة طبية' : p.stock > 0 ? 'متوفر' : 'غير متوفر'),
      ])),
    ]),
    if(p.description.isNotEmpty) Text(p.description),
    const SizedBox(height: 8),
    if((!p.rx && p.stock > 0) || cart.containsKey(p.id)) Row(children: [
      IconButton(tooltip: 'إنقاص', onPressed: placing || uncertain || !cart.containsKey(p.id) ? null : () => change(p,-1),icon:const Icon(Icons.remove_circle_outline)),
      Text('${cart[p.id] ?? 0}'),
      IconButton(tooltip: 'إضافة',onPressed: placing || uncertain || p.rx || p.stock <= (cart[p.id] ?? 0) ? null : () => change(p,1),icon:const Icon(Icons.add_circle_outline)),
    ]),
  ]));
  String status(String s) => const {'received':'تم استلام الطلب','confirmed':'تم التأكيد','preparing':'قيد التجهيز','out_for_delivery':'قيد التوصيل','delivered':'تم التسليم','cancelled':'ملغى'}[s] ?? 'قيد المتابعة';
  @override Widget build(BuildContext context) {
    final shown = products.where((p) => p.name.contains(search) || p.description.contains(search)).toList();
    final selected = products.where((p) => cart.containsKey(p.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Brand(),actions: [IconButton(tooltip:'تحديث',onPressed:loading || placing || uncertain ? null : refresh,icon:const Icon(Icons.refresh))]),
      body: SafeArea(child: ListView(padding: const EdgeInsets.all(20),children: [
        if(loading) const LinearProgressIndicator(),
        if(error != null) ...[InfoStrip(error!,warning:true),const SizedBox(height:12)],
        if(tab == 0) ...[
          const SectionHeading('صحتك تهمنا'),
          TextField(onChanged:(v)=>setState(()=>search=v.trim()),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'ابحث عن دواء أو منتج')),
          const SizedBox(height:16),
          if(!loading && shown.isEmpty) const EmptyView(icon:Icons.medication_outlined,title:'لا توجد منتجات متاحة',subtitle:'تظهر المنتجات بعد اعتماد الكتالوج من إدارة الصيدلية.'),
          for(final p in shown) Padding(padding:const EdgeInsets.only(bottom:12),child:product(p)),
        ],
        if(tab == 1) ...[
          const SectionHeading('سلة المشتريات'),
          if(cart.isEmpty) const EmptyView(icon:Icons.shopping_basket_outlined,title:'السلة فارغة',subtitle:'اختر المنتجات المتاحة من المتجر.'),
          for(final id in cart.keys.where((id) => !products.any((p) => p.id == id)))
            ListTile(title:const Text('منتج لم يعد في الكتالوج'),trailing:IconButton(
              tooltip:'حذف',icon:const Icon(Icons.delete_outline),onPressed:placing || uncertain ? null : () => setState(() {cart.remove(id);requestId = _requestId();}))),
          for(final p in selected) Padding(padding:const EdgeInsets.only(bottom:12),child:product(p,inCart:true)),
          if(cart.isNotEmpty) ...[
            const InfoStrip('الاستلام من الصيدلية والدفع عند الاستلام فقط. التوصيل والدفع الإلكتروني غير مفعّلين.'),
            const SizedBox(height:12),
            Text('الإجمالي: ${_money(total)}',style:Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height:12),
            ActionButton(placing?'جارٍ الإرسال…':uncertain?'إعادة محاولة نفس الطلب':'تأكيد الطلب',onPressed:placing || loading ? null : place),
          ],
        ],
        if(tab == 2) ...[
          const SectionHeading('طلباتي'),
          if(!loading && orders.isEmpty) const EmptyView(icon:Icons.receipt_long,title:'لا توجد طلبات',subtitle:'تظهر طلباتك المسجلة لدى الصيدلية هنا.'),
          for(final o in orders) Padding(padding:const EdgeInsets.only(bottom:12),child:Surface(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(status(o['status'] as String),style:Theme.of(context).textTheme.titleMedium),
            Text(o['id'] as String,style:const TextStyle(fontSize:12)),
            Text(_money((o['total_minor'] as num).toInt())),
          ]))),
        ],
        if(tab == 3) ...[
          const SectionHeading('حسابي'),
          Surface(child:Text(widget.user.email ?? 'حساب موثق')),
          const SizedBox(height:16),
          OutlinedButton.icon(onPressed:placing || uncertain ? null : () async {
            try {await widget.client.auth.signOut();}catch(_){if(mounted)notice(context,'تعذر تسجيل الخروج');}
          },icon:const Icon(Icons.logout),label:const Text('تسجيل الخروج')),
        ],
      ])),
      bottomNavigationBar: NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
        NavigationDestination(icon:Icon(Icons.storefront_outlined),label:'المتجر'),
        NavigationDestination(icon:Icon(Icons.shopping_cart_outlined),label:'السلة'),
        NavigationDestination(icon:Icon(Icons.receipt_long_outlined),label:'طلباتي'),
        NavigationDestination(icon:Icon(Icons.person_outline),label:'حسابي'),
      ]),
    );
  }
}
