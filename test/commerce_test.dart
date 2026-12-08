import 'package:flutter_test/flutter_test.dart';
import 'package:al_ola_pharmacy/features/store.dart';
import 'package:al_ola_pharmacy/features/commerce.dart';
void main(){test('checkout snapshots the cart, requires address for delivery and clears cart',(){final store=StoreState();final flow=CommerceState();addTearDown(store.dispose);addTearDown(flow.dispose);store.add(0);expect(flow.createOrder(store),isNull);flow.saveAddress('عنوان تجريبي');final order=flow.createOrder(store)!;expect(order.total,26.5);expect(store.count,0);expect(order.items[0],1);expect(flow.orders.length,1);});}
