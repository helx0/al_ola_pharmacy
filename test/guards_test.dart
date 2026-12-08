import 'package:flutter_test/flutter_test.dart';
import 'package:al_ola_pharmacy/features/store.dart';
import 'package:al_ola_pharmacy/features/commerce.dart';
void main(){
 test('Unavailable and prescription products cannot enter local cart',(){final s=StoreState();addTearDown(s.dispose);expect(s.add(4),isFalse);expect(s.add(7),isFalse);expect(s.add(-1),isFalse);expect(s.count,0);});
 test('Quantity is bounded and invalid increments are rejected',(){final s=StoreState();addTearDown(s.dispose);expect(s.add(0,amount:0),isFalse);expect(s.add(0,amount:150),isTrue);expect(s.count,99);s.delete(0);expect(s.count,0);});
 test('Card simulation cannot create a paid order',(){final s=StoreState();final c=CommerceState();addTearDown(s.dispose);addTearDown(c.dispose);s.add(0);c.setDelivery(false);c.selectMethod('بطاقة مدى / ائتمان');expect(c.createOrder(s),isNull);expect(s.count,1);c.selectMethod('الدفع عند الاستلام');expect(c.createOrder(s)?.total,14.5);});
}
