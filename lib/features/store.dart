import 'package:flutter/material.dart';


class Product {
 final String name; final double price; final int category; final IconData icon;
 final String detail; final bool available, prescription; final int image;
 const Product(this.name,this.price,this.category,this.icon,{this.detail='',this.available=true,this.prescription=false,this.image=-1});
 bool get canAdd=>available&&!prescription;
}
const products=[
 Product('مسكن للألم',14.50,0,Icons.medication_outlined,detail:'باراسيتامول 1 جم — 24 قرص',image:5),
 Product('فيتامين د3',68,4,Icons.medication_liquid,detail:'مكمل غذائي — بيانات نموذجية',image:6),
 Product('واقي شمس طبي',112,2,Icons.wb_sunny_outlined,detail:'العناية اليومية بالبشرة',image:7),
 Product('جهاز قياس الضغط',245,1,Icons.monitor_heart_outlined,detail:'جهاز قياس رقمي',image:8),
 Product('فيفادول إكسترا 1 جم',0,0,Icons.medication_outlined,detail:'20 قرص — غير متوفر في نموذج التصميم',available:false,image:9),
 Product('باراسيتامول للأطفال',18,3,Icons.medication_liquid,detail:'250 ملجم / 5 مل — 100 مل',image:10),
 Product('أدول 500 ملجم',11.25,0,Icons.medication_outlined,detail:'24 قرص',image:11),
 Product('أوغمنتين 1 جم',52,0,Icons.medication_outlined,detail:'14 قرص — يتطلب وصفة طبية',prescription:true,image:12),
];
const categories=['أدوية','مستلزمات طبية','العناية بالبشرة','أطفال','فيتامينات'];
const categoryIcons=[Icons.medication_outlined,Icons.medical_services_outlined,Icons.spa_outlined,Icons.child_care,Icons.medication_liquid];
class StoreState extends ChangeNotifier {
 final quantities=<int,int>{};final favorites=<int>{};final stockAlerts=<int>{};
 int get count=>quantities.values.fold(0,(a,b)=>a+b);
 double get total=>quantities.entries.fold(0.0,(a,e)=>a+products[e.key].price*e.value);
 bool add(int i,{int amount=1}){if(i<0||i>=products.length||!products[i].canAdd||amount<1)return false;quantities[i]=((quantities[i]??0)+amount).clamp(1,99).toInt();notifyListeners();return true;}
 void remove(int i){final q=quantities[i]??0;if(q<=1){quantities.remove(i);}else{quantities[i]=q-1;}notifyListeners();}
 void delete(int i){quantities.remove(i);notifyListeners();}
 void clear(){quantities.clear();notifyListeners();}
 void favorite(int i){if(!favorites.add(i))favorites.remove(i);notifyListeners();}
 void alert(int i){if(!stockAlerts.add(i))stockAlerts.remove(i);notifyListeners();}
}
class StoreImage extends StatelessWidget {
 final int index;final IconData fallback;const StoreImage(this.index,this.fallback,{super.key});
 @override Widget build(BuildContext context)=>index>=0&&index<13?Image.asset('assets/illustrations/art_$index.png',fit:BoxFit.contain,semanticLabel:'رسم توضيحي غير مطابق لعبوة المنتج',errorBuilder:(_,__,___)=>Icon(fallback,size:44,color:const Color(0xFF1C6090))):Icon(fallback,size:44,color:const Color(0xFF1C6090));
}
