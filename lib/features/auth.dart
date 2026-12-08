import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class AuthPage extends StatefulWidget {
  final String mode;
  const AuthPage({super.key,required this.mode});
  @override State<AuthPage> createState()=>_AuthPageState();
}
class _AuthPageState extends State<AuthPage> {
  final form=GlobalKey<FormState>();
  final name=TextEditingController(), contact=TextEditingController(), password=TextEditingController(), confirm=TextEditingController();
  bool email=false, hidden=true, confirmHidden=true;
  bool get login=>widget.mode=='login'; bool get reset=>widget.mode=='reset';
  String get title=>login?'مرحباً بعودتك':reset?'استعادة الرمز / كلمة المرور':'إنشاء حساب جديد';
  @override void dispose(){name.dispose();contact.dispose();password.dispose();confirm.dispose();super.dispose();}
  void submit(){if(form.currentState!.validate()){Navigator.pushNamed(context,'/otp',arguments:OtpArgs(contact.text.trim(),email,reset));}}
  Widget field(String label,TextEditingController c,{String? hint,IconData? icon,bool secret=false,bool second=false,TextInputType? keyboard,String? Function(String?)? validator})=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:Theme.of(context).textTheme.labelLarge),const SizedBox(height:8),TextFormField(controller:c,keyboardType:keyboard,obscureText:secret&&(second?confirmHidden:hidden),textDirection:keyboard==TextInputType.phone||keyboard==TextInputType.emailAddress?TextDirection.ltr:null,decoration:InputDecoration(hintText:hint,prefixIcon:icon==null?null:Icon(icon,color:AppColors.primary),suffixIcon:secret?IconButton(icon:Icon((second?confirmHidden:hidden)?Icons.visibility_outlined:Icons.visibility_off_outlined),onPressed:()=>setState((){if(second){confirmHidden=!confirmHidden;}else{hidden=!hidden;}})):null),validator:validator??(v)=>v==null||v.trim().isEmpty?'هذا الحقل مطلوب':null)]);
  @override Widget build(BuildContext context)=>AuthShell(title:title,guest:login,child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Segment(first:reset?'عبر واتساب':login?'رقم الجوال':'برقم الجوال',second:reset?'البريد الإلكتروني':login?'البريد الإلكتروني':'بالبريد الإلكتروني',secondSelected:email,onChange:(v)=>setState((){email=v;contact.clear();})),const SizedBox(height:16),
    if(!login&&!reset) ...[field('الاسم الكامل',name,hint:'مثال: سارة أحمد الغامدي',icon:Icons.person_outline,validator:login?(_)=>null:null),const SizedBox(height:16)],
    field(email?'البريد الإلكتروني':reset?'رقم الجوال المسجل':login?'رقم الجوال':'رقم الجوال (واتساب)',contact,hint:email?'name@example.com':'05X XXX XXXX',icon:email?Icons.mail_outline:Icons.phone_android,keyboard:email?TextInputType.emailAddress:TextInputType.phone,validator:(v){final value=v?.trim()??'';if(email){return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value)?null:'أدخل بريداً إلكترونياً صحيحاً';}return RegExp(r'^\+?[0-9٠-٩\s-]{7,18}$').hasMatch(value)?null:'أدخل رقم جوال صحيحاً';}),const SizedBox(height:16),
    if(login) Align(alignment:AlignmentDirectional.centerEnd,child:TextButton(onPressed:()=>openPage(context,'/reset'),child:const Text('نسيت الرمز / كلمة المرور؟'))),
    field(reset?'الرمز / كلمة المرور الجديدة':'الرمز / كلمة المرور',password,hint:login?'••••••••':reset?'أدخل الرمز الجديد':'8 أحرف أو أرقام على الأقل',icon:Icons.lock_outline,secret:true,validator:(v)=>(v??'').length<8?'أدخل 8 أحرف أو أرقام على الأقل':null),
    if(!login)...[const SizedBox(height:16),field(reset?'تأكيد الرمز الجديد':'تأكيد كلمة المرور',confirm,hint:'أعد إدخال كلمة المرور',secret:true,second:true,validator:(v)=>v!=password.text?'كلمتا المرور غير متطابقتين.':null)],
    const SizedBox(height:24),ActionButton(login?'متابعة للتحقق':reset?'إرسال رمز التحقق عبر ${email?'البريد الإلكتروني':'واتساب'}':'إرسال رمز التفعيل عبر ${email?'البريد الإلكتروني':'واتساب'}',onPressed:submit),
    if(login)...[const SizedBox(height:24),const Row(children:[Expanded(child:Divider()),Padding(padding:EdgeInsets.symmetric(horizontal:8),child:Text('أو الدخول السريع عبر',style:TextStyle(fontSize:12))),Expanded(child:Divider())]),const SizedBox(height:16),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:()=>notice(context,'Google غير مربوط بخادم المصادقة بعد'),icon:const Text('G',style:TextStyle(fontSize:22,fontWeight:FontWeight.bold)),label:const Text('Google'))),const SizedBox(width:12),Expanded(child:OutlinedButton.icon(onPressed:()=>notice(context,'Apple غير مربوط بخادم المصادقة بعد'),icon:const Icon(Icons.apple),label:const Text('Apple')))])],
    const SizedBox(height:16),Wrap(alignment:WrapAlignment.center,crossAxisAlignment:WrapCrossAlignment.center,children:[if(!reset)Text(login?'ليس لديك حساب؟':'لديك حساب بالفعل؟'),TextButton(onPressed:()=>login?openPage(context,'/register'):replacePage(context,'/login'),child:Text(login?'إنشاء حساب جديد':reset?'العودة إلى تسجيل الدخول':'تسجيل الدخول'))]),
    const Text('نسخة تجريبية — لا يتم إرسال بيانات المصادقة إلى خادم.',textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:AppColors.secondaryText)),
  ])));
}
class AuthShell extends StatelessWidget {
  final String title;final Widget child;final bool guest;
  const AuthShell({super.key,required this.title,required this.child,this.guest=false});
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:AppColors.deep,body:SafeArea(child:LayoutBuilder(builder:(context,c)=>SingleChildScrollView(child:ConstrainedBox(constraints:BoxConstraints(minHeight:c.maxHeight),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Padding(padding:const EdgeInsets.fromLTRB(24,16,24,32),child:Column(children:[Align(alignment:guest?AlignmentDirectional.centerEnd:AlignmentDirectional.centerStart,child:guest?Pill('تصفح كزائر',dark:true,icon:Icons.arrow_back,onTap:()=>replacePage(context,'/home')):IconButton(onPressed:()=>Navigator.canPop(context)?Navigator.pop(context):replacePage(context,'/login'),icon:const Icon(Icons.arrow_forward,color:Colors.white))),const SizedBox(height:16),const Logo(size:64),const SizedBox(height:4),Text('صيدلية العلا',style:Theme.of(context).textTheme.titleMedium?.copyWith(color:Colors.white)),const SizedBox(height:24),Text(title,textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineLarge?.copyWith(color:Colors.white))])),Container(constraints:BoxConstraints(minHeight:(c.maxHeight-240).clamp(0.0,double.infinity).toDouble()),padding:const EdgeInsets.fromLTRB(24,32,24,24),decoration:const BoxDecoration(color:AppColors.background,borderRadius:BorderRadius.vertical(top:Radius.circular(24))),child:child)]))))));
}
class Segment extends StatelessWidget {
  final String first,second;final bool secondSelected;final ValueChanged<bool> onChange;
  const Segment({super.key,required this.first,required this.second,required this.secondSelected,required this.onChange});
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:AppColors.ice,borderRadius:BorderRadius.circular(16)),child:Row(children:List.generate(2,(i){final active=secondSelected==(i==1);return Expanded(child:Material(color:active?Colors.white:Colors.transparent,borderRadius:BorderRadius.circular(8),child:InkWell(borderRadius:BorderRadius.circular(8),onTap:()=>onChange(i==1),child:Padding(padding:const EdgeInsets.symmetric(vertical:12,horizontal:4),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(i==0?Icons.phone_android:Icons.mail_outline,size:18,color:active?AppColors.primary:AppColors.secondaryText),const SizedBox(width:4),Flexible(child:Text(i==0?first:second,textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:active?AppColors.primary:AppColors.secondaryText)))])))));})));
}
class OtpArgs {final String contact;final bool email,reset;const OtpArgs(this.contact,this.email,this.reset);}
class OtpPage extends StatefulWidget {
  final OtpArgs args;const OtpPage({super.key,required this.args});
  @override State<OtpPage> createState()=>_OtpPageState();
}
class _OtpPageState extends State<OtpPage> {
  final fields=List.generate(4,(_)=>TextEditingController()); final focus=List.generate(4,(_)=>FocusNode());
  Timer? timer;int seconds=54;late bool email=widget.args.email;String? error;
  @override void initState(){super.initState();startTimer();}
  void startTimer(){timer?.cancel();timer=Timer.periodic(const Duration(seconds:1),(t){if(seconds<=1){t.cancel();}if(mounted)setState(()=>seconds=seconds>0?seconds-1:0);});}
  @override void dispose(){timer?.cancel();for(final c in fields){c.dispose();}for(final f in focus){f.dispose();}super.dispose();}
  void verify(){if(fields.map((c)=>c.text).join()!='4821'){setState(()=>error='رمز التجربة غير صحيح. استخدم 4821.');return;}if(widget.args.reset){Navigator.of(context).pushNamedAndRemoveUntil('/login',(_)=>false);}else{Navigator.of(context).pushNamedAndRemoveUntil('/home',(_)=>false);}}
  @override Widget build(BuildContext context)=>AuthShell(title:'أدخل رمز التحقق',child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Segment(first:'واتساب',second:'البريد',secondSelected:email,onChange:(v)=>setState(()=>email=v)),const SizedBox(height:24),const Center(child:Pill('التحقق التجريبي المحلي')),const SizedBox(height:24),const Icon(Icons.mail_outline,size:44,color:AppColors.primary),const SizedBox(height:16),Text('معاينة التحقق عبر ${email?'البريد':'واتساب'} إلى',textAlign:TextAlign.center),Text(widget.args.contact,textDirection:TextDirection.ltr,textAlign:TextAlign.center,style:Theme.of(context).textTheme.titleMedium),const SizedBox(height:24),Directionality(textDirection:TextDirection.ltr,child:Row(children:List.generate(4,(i)=>Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:TextField(controller:fields[i],focusNode:focus[i],keyboardType:TextInputType.number,textAlign:TextAlign.center,maxLength:1,inputFormatters:[FilteringTextInputFormatter.digitsOnly],style:const TextStyle(fontSize:24),decoration:const InputDecoration(counterText:'',hintText:'•'),onChanged:(v){setState(()=>error=null);if(v.isNotEmpty&&i<3)focus[i+1].requestFocus();if(v.isEmpty&&i>0)focus[i-1].requestFocus();})))))),if(error!=null)Text(error!,style:const TextStyle(color:AppColors.error)),const SizedBox(height:16),TextButton(onPressed:seconds==0?(){setState(()=>seconds=54);startTimer();notice(context,'رمز التجربة 4821 — لم يتم إرسال رسالة حقيقية');}:null,child:Text(seconds==0?'إعادة الإرسال عبر ${email?'البريد':'واتساب'}':'إعادة الإرسال خلال 00:${seconds.toString().padLeft(2,'0')}')),TextButton(onPressed:()=>Navigator.pop(context),child:const Text('تغيير رقم الجوال / البريد الإلكتروني')),const SizedBox(height:24),ActionButton('تأكيد',icon:Icons.check,onPressed:verify),const SizedBox(height:16),const Text('لا يتم التحقق من الهوية أو إرسال الرسائل في هذه النسخة',textAlign:TextAlign.center,style:TextStyle(fontSize:12)),const SizedBox(height:8),const Text('رمز التجربة: 4821 (لا يتم إرسال رسائل حقيقية)',textAlign:TextAlign.center,style:TextStyle(color:AppColors.primary,fontSize:12))]));
}
