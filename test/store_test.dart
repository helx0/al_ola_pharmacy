import 'package:flutter_test/flutter_test.dart';
import 'package:al_ola_pharmacy/features/store.dart';
void main(){
  test('Cart count and prices follow quantities',(){
    final store=StoreState();
    addTearDown(store.dispose);
    store.add(0);store.add(0);store.add(1);
    expect(store.count,3);expect(store.total,97.0);
    store.remove(0);expect(store.total,82.5);
    store.remove(0);store.remove(1);expect(store.count,0);expect(store.total,0);
  });
  test('Favorite is a toggle',(){
    final store=StoreState();addTearDown(store.dispose);
    store.favorite(0);expect(store.favorites.contains(0),isTrue);
    store.favorite(0);expect(store.favorites.contains(0),isFalse);
  });
}
