import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';

const blueGradient = LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [AppColors.primary, AppColors.deep]);

class SectionHeading extends StatelessWidget {
  final String title; final String? action; final VoidCallback? onTap;
  const SectionHeading(this.title,{super.key,this.action,this.onTap});
  @override Widget build(BuildContext context)=>Row(children:[Expanded(child:Text(title,style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.w700))),if(action!=null) TextButton(onPressed:onTap,child:Text(action!))]);
}
class Surface extends StatelessWidget {
  final Widget child; final Color color; final EdgeInsetsGeometry padding; final double radius; final VoidCallback? onTap;
  const Surface({super.key,required this.child,this.color=Colors.white,this.padding=const EdgeInsets.all(16),this.radius=20,this.onTap});
  @override Widget build(BuildContext context)=>Material(color:color,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(radius),side:BorderSide(color:AppColors.outline.withOpacity(.38))),clipBehavior:Clip.antiAlias,child:InkWell(onTap:onTap,child:Padding(padding:padding,child:child)));
}
class InfoStrip extends StatelessWidget {
  final String text; final IconData icon; final bool warning;
  const InfoStrip(this.text,{super.key,this.icon=Icons.info_outline,this.warning=false});
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:warning?const Color(0xFFFFE9E2):AppColors.ice,borderRadius:BorderRadius.circular(12)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:warning?AppColors.error:AppColors.primary,size:21),const SizedBox(width:8),Expanded(child:Text(text,style:const TextStyle(fontSize:12)))]));
}
class IconTile extends StatelessWidget {
  final IconData icon; final Color color; final double size;
  const IconTile(this.icon,{super.key,this.color=AppColors.primary,this.size=48});
  @override Widget build(BuildContext context)=>Container(width:size,height:size,decoration:BoxDecoration(color:color.withOpacity(.10),borderRadius:BorderRadius.circular(size*.3)),child:Icon(icon,color:color,size:size*.53));
}
class Counter extends StatelessWidget {
  final int value; final VoidCallback? minus,plus;
  const Counter(this.value,{super.key,this.minus,this.plus});
  @override Widget build(BuildContext context)=>Container(decoration:BoxDecoration(color:AppColors.ice,borderRadius:BorderRadius.circular(14)),child:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(tooltip:'إنقاص الكمية',onPressed:minus,icon:const Icon(Icons.remove,size:19)),Text('$value',style:const TextStyle(fontWeight:FontWeight.bold)),IconButton(tooltip:'زيادة الكمية',onPressed:plus,icon:const Icon(Icons.add,size:19))]));
}
class MainNav extends StatelessWidget {
  final int selected; const MainNav(this.selected,{super.key});
  static const routes=['/home','/categories','/consult','/orders','/account'];
  static const labels=['الرئيسية','الأقسام','الصيدلاني','طلباتي','حسابي'];
  static const icons=[Icons.home_outlined,Icons.grid_view_rounded,Icons.forum_outlined,Icons.receipt_long_outlined,Icons.person_outline];
  @override Widget build(BuildContext context)=>SafeArea(top:false,child:Padding(padding:const EdgeInsets.fromLTRB(10,6,10,8),child:Material(color:AppColors.primary,borderRadius:BorderRadius.circular(18),clipBehavior:Clip.antiAlias,child:Row(children:List.generate(5,(i)=>Expanded(child:InkWell(onTap:i==selected?null:(){Navigator.of(context).pushNamedAndRemoveUntil(routes[i],(r)=>false);},child:Padding(padding:const EdgeInsets.symmetric(vertical:9),child:Column(mainAxisSize:MainAxisSize.min,children:[Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:3),decoration:BoxDecoration(color:i==selected?Colors.white.withOpacity(.20):Colors.transparent,borderRadius:BorderRadius.circular(30)),child:Icon(icons[i],color:Colors.white,size:23)),const SizedBox(height:3),Text(labels[i],maxLines:1,style:TextStyle(color:Colors.white,fontSize:10,fontWeight:i==selected?FontWeight.w700:FontWeight.w400))])))))))));
}
class EmptyView extends StatelessWidget {
  final IconData icon;final String title,subtitle;final Widget? action;
  const EmptyView({super.key,required this.icon,required this.title,required this.subtitle,this.action});
  @override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:28,horizontal:12),child:Column(children:[IconTile(icon,size:88),const SizedBox(height:18),Text(title,textAlign:TextAlign.center,style:Theme.of(context).textTheme.headlineMedium),const SizedBox(height:8),Text(subtitle,textAlign:TextAlign.center,style:const TextStyle(color:AppColors.secondaryText)),if(action!=null)...[const SizedBox(height:16),action!]]));
}
class PremiumPage extends StatelessWidget {
  final String title;final List<Widget> children;final Widget? bottom;final List<Widget>? actions;final int? tab;final Color? background;
  const PremiumPage({super.key,required this.title,required this.children,this.bottom,this.actions,this.tab,this.background});
  @override Widget build(BuildContext context)=>Scaffold(backgroundColor:background,appBar:AppBar(title:Text(title),centerTitle:true,actions:actions,leading:Navigator.canPop(context)?null:IconButton(tooltip:'الرئيسية',onPressed:()=>Navigator.of(context).pushNamedAndRemoveUntil('/home',(_)=>false),icon:const Icon(Icons.home_outlined))),body:SafeArea(bottom:bottom==null&&tab==null,child:ListView(padding:const EdgeInsets.fromLTRB(24,12,24,24),children:[for(final w in children)Padding(padding:const EdgeInsets.only(bottom:12),child:w)])),bottomNavigationBar:bottom!=null?SafeArea(top:false,child:Container(padding:const EdgeInsets.fromLTRB(20,12,20,12),decoration:const BoxDecoration(color:Colors.white,boxShadow:[BoxShadow(color:Color(0x12004A75),blurRadius:12,offset:Offset(0,-3))]),child:bottom)):tab!=null?MainNav(tab!):null);
}
Widget routeAction(BuildContext context,String label,String route,{IconData icon=Icons.arrow_back})=>ActionButton(label,icon:icon,onPressed:()=>openPage(context,route));
