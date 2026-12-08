import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import 'store.dart';
import '../core/premium_ui.dart';

String money(double value) => '${value.toStringAsFixed(2)} ر.ي';
class DemoOrder {
  final String id, address, method;
  final Map<int,int> items;
  final double delivery;
  DemoOrder(this.id,this.address,this.method,Map<int,int> items,this.delivery):items=Map.unmodifiable(items);
  double get subtotal=>items.entries.fold(0.0,(sum,e)=>sum+products[e.key].price*e.value);
  double get total=>subtotal+delivery;
}
class CommerceState extends ChangeNotifier {
  bool delivery=true;
  String address='';
  String method='الدفع عند الاستلام';
  final addresses=<String>[];
  final orders=<DemoOrder>[];
  double get fee=>delivery?12:0;
  void setDelivery(bool value){delivery=value;notifyListeners();}
  void selectAddress(String value){address=value;notifyListeners();}
  void saveAddress(String value){if(!addresses.contains(value))addresses.add(value);selectAddress(value);}
  void selectMethod(String value){method=value;notifyListeners();}
  DemoOrder? createOrder(StoreState store){if(store.count==0||(delivery&&address.isEmpty)||method!='الدفع عند الاستلام')return null;final order=DemoOrder('OLA-${9482+orders.length}',delivery?address:'استلام من الفرع',method,store.quantities,fee);orders.insert(0,order);store.clear();notifyListeners();return order;}
}
class FlowPage extends StatelessWidget {
  final String title; final List<Widget> children; final Widget? bottom;
  const FlowPage({super.key,required this.title,required this.children,this.bottom});
  @override Widget build(BuildContext context)=>PremiumPage(title:title,children:children,bottom:bottom,tab:title=='طلباتي'?3:null);
}
class Panel extends StatelessWidget {
  final Widget child; final Color color;
  const Panel({super.key,required this.child,this.color=Colors.white});
  @override Widget build(BuildContext context)=>Material(color:color,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:AppColors.outline.withOpacity(.45))),clipBehavior:Clip.antiAlias,child:Padding(padding:const EdgeInsets.all(16),child:child));
}
class SectionTitle extends StatelessWidget {
  final String text;const SectionTitle(this.text,{super.key});
  @override Widget build(BuildContext context)=>Text(text,style:Theme.of(context).textTheme.titleMedium);
}
class MoneyLine extends StatelessWidget {
  final String label;final double amount;final bool total;
  const MoneyLine(this.label,this.amount,{super.key,this.total=false});
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:6),child:Row(children:[Expanded(child:Text(label,style:total?Theme.of(context).textTheme.titleMedium:null)),Text(money(amount),style:TextStyle(color:total?AppColors.primary:AppColors.ink,fontWeight:total?FontWeight.bold:FontWeight.normal,fontSize:total?20:14))]));
}
class CartFlow extends StatelessWidget {
 final StoreState store;final CommerceState flow;const CartFlow({super.key,required this.store,required this.flow});
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:Listenable.merge([store,flow]),builder:(context,_)=>FlowPage(title:'سلة المشتريات',children:[Text('${store.count} أصناف'),if(store.count==0)const Panel(child:Center(child:Text('سلة المشتريات فارغة'))),const SectionTitle('المنتجات'),for(final e in store.quantities.entries)Panel(child:Row(children:[SizedBox(width:65,height:65,child:StoreImage(products[e.key].image,products[e.key].icon)),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(products[e.key].name,style:Theme.of(context).textTheme.titleMedium),Text(money(products[e.key].price*e.value)),Row(children:[IconButton(onPressed:()=>store.add(e.key),icon:const Icon(Icons.add_circle_outline)),Text('${e.value}'),IconButton(onPressed:()=>store.remove(e.key),icon:const Icon(Icons.remove_circle_outline))])]))])),const SectionTitle('طريقة الاستلام'),Panel(child:Column(children:[RadioListTile<bool>(value:true,groupValue:flow.delivery,onChanged:(v)=>flow.setDelivery(v!),title:const Text('توصيل سريع'),subtitle:const Text('30–45 دقيقة · 12 ر.ي (تجريبي)'),secondary:const Icon(Icons.local_shipping_outlined)),RadioListTile<bool>(value:false,groupValue:flow.delivery,onChanged:(v)=>flow.setDelivery(v!),title:const Text('استلام من الفرع'),subtitle:const Text('مجاناً'),secondary:const Icon(Icons.storefront))])),Panel(child:Column(children:[MoneyLine('المجموع الفرعي',store.total),MoneyLine('رسوم التوصيل',store.count==0?0:flow.fee),const Divider(),MoneyLine('الإجمالي',store.total+(store.count==0?0:flow.fee),total:true)]))],bottom:ActionButton(flow.delivery?'المتابعة لاختيار العنوان':'المتابعة للدفع',onPressed:store.count==0?null:()=>openPage(context,flow.delivery?'/address':'/checkout'))));
}
class AddressFlow extends StatefulWidget {
 final CommerceState flow;const AddressFlow({super.key,required this.flow});
 @override State<AddressFlow> createState()=>_AddressFlowState();
}
class _AddressFlowState extends State<AddressFlow>{
 final city=TextEditingController(),district=TextEditingController(),street=TextEditingController();final key=GlobalKey<FormState>();
 bool save=true;
 @override void dispose(){city.dispose();district.dispose();street.dispose();super.dispose();}
 Widget field(String label,TextEditingController c)=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextFormField(controller:c,decoration:InputDecoration(labelText:label),validator:(v)=>v==null||v.trim().isEmpty?'هذا الحقل مطلوب':null));
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:widget.flow,builder:(context,_)=>FlowPage(title:'عنوان التوصيل',children:[const SectionTitle('العناوين المحفوظة'),if(widget.flow.addresses.isEmpty)const Panel(child:Text('لا توجد عناوين محفوظة بعد.')),for(final a in widget.flow.addresses)Panel(child:RadioListTile<String>(value:a,groupValue:widget.flow.address,onChanged:(v)=>widget.flow.selectAddress(v!),title:Text(a),secondary:const Icon(Icons.home_outlined))),const SectionTitle('إضافة عنوان جديد'),Panel(child:Form(key:key,child:Column(children:[field('المدينة',city),field('الحي',district),field('اسم الشارع والوصف',street),CheckboxListTile(value:save,onChanged:(v)=>setState(()=>save=v!),title:const Text('حفظ العنوان في القائمة')),OutlinedButton.icon(onPressed:(){if(key.currentState!.validate()){final a='${city.text.trim()}، ${district.text.trim()}، ${street.text.trim()}';if(save){widget.flow.saveAddress(a);}else{widget.flow.selectAddress(a);}notice(context,'تم تحديد العنوان محلياً');}},icon:const Icon(Icons.add_location_alt_outlined),label:const Text('تحديد العنوان'))]))),if(widget.flow.address.isNotEmpty)Panel(child:Text('العنوان المحدد: ${widget.flow.address}'))],bottom:ActionButton('تأكيد العنوان والمتابعة للدفع',onPressed:widget.flow.address.isEmpty?null:()=>openPage(context,'/checkout'))));
}
class CheckoutFlow extends StatelessWidget {
 final StoreState store;final CommerceState flow;const CheckoutFlow({super.key,required this.store,required this.flow});
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:Listenable.merge([store,flow]),builder:(context,_)=>FlowPage(title:'الدفع وتأكيد الطلب',children:[const Panel(color:AppColors.ice,child:Text('نسخة تجريبية: لا يتم خصم أي مبلغ أو إرسال طلب إلى الصيدلية.')),Panel(child:ListTile(contentPadding:EdgeInsets.zero,leading:const Icon(Icons.location_on_outlined,color:AppColors.primary),title:Text(flow.delivery?(flow.address.isEmpty?'حدد العنوان':flow.address):'استلام من الفرع'),subtitle:Text(flow.delivery?'توصيل سريع':'مجاناً'),trailing:flow.delivery?TextButton(onPressed:()=>openPage(context,'/address'),child:const Text('تغيير')):null)),Row(children:[const Expanded(child:SectionTitle('طريقة الدفع')),TextButton(onPressed:()=>openPage(context,'/add_card'),child:const Text('+ إضافة بطاقة جديدة'))]),Panel(child:Column(children:[for(final method in ['بطاقة مدى / ائتمان','الدفع عند الاستلام'])RadioListTile<String>(value:method,groupValue:flow.method,onChanged:(v)=>flow.selectMethod(v!),title:Text(method),subtitle:Text(method.startsWith('بطاقة')?'محاكاة فقط — لا تدخل بيانات بطاقة':'نقداً أو عبر شبكة المندوب'),secondary:Icon(method.startsWith('بطاقة')?Icons.credit_card:Icons.payments_outlined))])),const SectionTitle('ملخص الفاتورة'),Panel(child:Column(children:[MoneyLine('قيمة المنتجات (${store.count} أصناف)',store.total),MoneyLine('التوصيل السريع',store.count==0?0:flow.fee),const Divider(),MoneyLine('الإجمالي المستحق',store.total+(store.count==0?0:flow.fee),total:true)])),TextButton(onPressed:()=>openPage(context,'/payment_failed'),child:const Text('معاينة حالة تعذر إتمام الدفع'))],bottom:ActionButton('تأكيد الطلب التجريبي',icon:Icons.lock_outline,onPressed:store.count==0||(flow.delivery&&flow.address.isEmpty)?null:(){if(flow.method.startsWith('بطاقة')){openPage(context,'/payment_failed');return;}final order=flow.createOrder(store);if(order!=null)Navigator.of(context).pushNamedAndRemoveUntil('/tracking',(r)=>r.settings.name=='/home',arguments:order);} )));
}
class CardPreview extends StatelessWidget {
 const CardPreview({super.key});
 @override Widget build(BuildContext context)=>FlowPage(title:'إضافة بطاقة جديدة',children:[Panel(color:AppColors.primary,child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('بطاقة دفع إلكتروني',style:TextStyle(color:Colors.white)),SizedBox(height:30),Text('4571 •••• •••• 4821',textDirection:TextDirection.ltr,style:TextStyle(color:Colors.white,fontSize:23)),SizedBox(height:24),Text('حامل البطاقة — EXAMPLE',style:TextStyle(color:Colors.white)),Text('08/28',style:TextStyle(color:Colors.white))])),for(final label in ['رقم البطاقة','الاسم كما يظهر على البطاقة','تاريخ الانتهاء','رمز الأمان (CVV)'])TextField(enabled:false,decoration:InputDecoration(labelText:label)),const Panel(color:AppColors.ice,child:Text('إدخال بيانات البطاقة معطل حتى ربط بوابة دفع معتمدة. هذه معاينة بصرية فقط.'))],bottom:ActionButton('العودة إلى الدفع',onPressed:()=>Navigator.pop(context)));
}
class PaymentFailed extends StatelessWidget {
 final CommerceState flow;const PaymentFailed({super.key,required this.flow});
 @override Widget build(BuildContext context)=>FlowPage(title:'حالة عملية الدفع',children:[const SizedBox(height:24),const Icon(Icons.credit_card_off,size:80,color:AppColors.error),Text('تعذر إتمام عملية الدفع',textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),const Text('هذه محاكاة لفشل الدفع. لم يتم الاتصال بالبنك أو تنفيذ أي معاملة.',textAlign:TextAlign.center),const Panel(color:AppColors.ice,child:ListTile(leading:Icon(Icons.verified_user_outlined,color:AppColors.primary),title:Text('لم يتم خصم أي مبلغ في التجربة'))),ActionButton('إعادة المحاولة',icon:Icons.refresh,onPressed:()=>Navigator.pop(context)),OutlinedButton.icon(onPressed:(){flow.selectMethod('الدفع عند الاستلام');Navigator.pop(context);},icon:const Icon(Icons.payments_outlined),label:const Text('تغيير طريقة الدفع (الدفع عند الاستلام)'))]);
}
class OrdersPage extends StatefulWidget {
 final CommerceState flow;const OrdersPage({super.key,required this.flow});
 @override State<OrdersPage> createState()=>_OrdersPageState();
}
class _OrdersPageState extends State<OrdersPage>{
 bool previous=false;
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:widget.flow,builder:(context,_)=>PremiumPage(title:'طلباتي',tab:3,actions:[IconButton(tooltip:'السلة الحالية',onPressed:()=>openPage(context,'/cart'),icon:const Icon(Icons.shopping_cart_outlined))],children:[SegmentedButton<bool>(segments:[ButtonSegment(value:false,label:Text('الحالية (${widget.flow.orders.length})')),const ButtonSegment(value:true,label:Text('السابقة (0)'))],selected:{previous},onSelectionChanged:(v)=>setState(()=>previous=v.first)),if(previous||widget.flow.orders.isEmpty)EmptyView(icon:Icons.receipt_long_outlined,title:previous?'لا توجد طلبات سابقة':'لا توجد طلبات حالية',subtitle:'الطلبات المحلية تظهر بعد إتمام تجربة الشراء.',action:OutlinedButton(onPressed:()=>openPage(context,'/home'),child:const Text('تصفح المتجر'))),if(!previous)for(final order in widget.flow.orders)Surface(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Row(children:[Expanded(child:Text('#${order.id}',style:Theme.of(context).textTheme.titleMedium)),const Pill('طلب تجريبي')]),const Divider(),for(final e in order.items.entries)Padding(padding:const EdgeInsets.only(bottom:6),child:Row(children:[SizedBox(width:44,height:44,child:StoreImage(products[e.key].image,products[e.key].icon)),const SizedBox(width:8),Expanded(child:Text(products[e.key].name)),Text('× ${e.value}')])),MoneyLine('الإجمالي',order.total,total:true),Row(children:[Expanded(child:FilledButton(onPressed:()=>Navigator.pushNamed(context,'/tracking',arguments:order),child:const Text('تتبع الطلب'))),const SizedBox(width:8),Expanded(child:OutlinedButton(onPressed:()=>Navigator.pushNamed(context,'/order_detail',arguments:order),child:const Text('التفاصيل')))])]))]));
}
class TrackingPage extends StatelessWidget {
 final DemoOrder order;const TrackingPage({super.key,required this.order});
 @override Widget build(BuildContext context)=>FlowPage(title:'تتبع الطلب',children:[Panel(color:AppColors.ice,child:Column(children:[const Icon(Icons.local_shipping_outlined,size:56,color:AppColors.primary),Text('#${order.id}'),const SectionTitle('تم إنشاء طلب تجريبي'),const Text('لا يوجد مندوب أو توصيل فعلي.')])),const SectionTitle('مراحل تنفيذ الطلب'),Panel(child:Column(children:[for(final (i,label) in ['تم تأكيد واستلام الطلب','اعتماد الصيدلي للروشتة عند الحاجة','تجهيز الأدوية وتغليفها','المندوب في الطريق إليك','تم التسليم'].indexed)ListTile(leading:Icon(i==0?Icons.check_circle:Icons.radio_button_unchecked,color:i==0?AppColors.primary:AppColors.outline),title:Text(label),subtitle:Text(i==0?'محلياً في التجربة':'لم تبدأ'))])),OutlinedButton(onPressed:()=>Navigator.pushNamed(context,'/order_detail',arguments:order),child:const Text('تفاصيل الطلب'))],bottom:ActionButton('كل طلباتي',onPressed:()=>openPage(context,'/orders')));
}
class OrderDetail extends StatelessWidget {
 final DemoOrder order;final StoreState store;const OrderDetail({super.key,required this.order,required this.store});
 @override Widget build(BuildContext context)=>FlowPage(title:'تفاصيل الطلب',children:[Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[SectionTitle('#${order.id}'),const Text('طلب تجريبي'),ListTile(leading:const Icon(Icons.location_on_outlined),title:Text(order.address)),ListTile(leading:const Icon(Icons.payments_outlined),title:Text(order.method))])),const SectionTitle('الأصناف المطلوبة'),Panel(child:Column(children:[for(final e in order.items.entries)ListTile(contentPadding:EdgeInsets.zero,title:Text(products[e.key].name),subtitle:Text('الكمية: ${e.value}'),trailing:Text(money(products[e.key].price*e.value))),const Divider(),MoneyLine('المجموع الفرعي',order.subtotal),MoneyLine('التوصيل',order.delivery),MoneyLine('الإجمالي',order.total,total:true)])),ActionButton('إعادة طلب نفس الأصناف',onPressed:(){for(final e in order.items.entries){for(var i=0;i<e.value;i++){store.add(e.key);}}openPage(context,'/cart');}),OutlinedButton(onPressed:()=>openPage(context,'/complaint'),child:const Text('طلب إرجاع أو تقديم شكوى'))]);
}
