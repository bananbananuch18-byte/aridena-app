import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ComponentItem {
  final String id;
  String name;
  int qty;
  String unit;
  int perProduct;
  int reorder;
  int critical;

  ComponentItem({
    required this.id,
    required this.name,
    required this.qty,
    required this.unit,
    required this.perProduct,
    required this.reorder,
    required this.critical,
  });

  Map<String, dynamic> toMap() {
    return { 'name': name, 'qty': qty, 'unit': unit, 'perProduct': perProduct, 'reorder': reorder, 'critical': critical };
  }

  factory ComponentItem.fromMap(String id, Map<String, dynamic> map) {
    return ComponentItem(
      id: id,
      name: map['name'], qty: map['qty'], unit: map['unit'], perProduct: map['perProduct'], reorder: map['reorder'], critical: map['critical']
    );
  }
}

class Order {
  final String id;
  final String componentName;
  final String supplier;
  final int quantity;
  final DateTime date;

  Order({
    required this.id,
    required this.componentName,
    required this.supplier,
    required this.quantity,
    required this.date,
  });
  
  // --- ИЗМЕНЕНИЕ ЗДЕСЬ ---
  Map<String, dynamic> toMap() => {
    'componentName': componentName,
    'supplier': supplier,
    'quantity': quantity,
    'date': Timestamp.fromDate(date), // Явно преобразуем дату в Timestamp
  };

  factory Order.fromMap(String id, Map<String, dynamic> map) => Order(
    id: id,
    componentName: map['componentName'], supplier: map['supplier'], quantity: map['quantity'], date: (map['date'] as Timestamp).toDate(),
  );
}

class StockManager extends ChangeNotifier {
  List<ComponentItem> _components = [];
  List<Order> _orders = [];

  final CollectionReference _componentsCollection = FirebaseFirestore.instance.collection('components');
  final CollectionReference _ordersCollection = FirebaseFirestore.instance.collection('orders');

  List<ComponentItem> get components => _components;
  List<Order> get orders => _orders;

  StockManager() {
    _seedInitialDataIfNeeded();
    _listenToComponents();
    _listenToOrders();
  }
  
  Future<void> _seedInitialDataIfNeeded() async {
    final snapshot = await _componentsCollection.limit(1).get();
    if (snapshot.docs.isEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      _getInitialData().forEach((component) {
        final docRef = _componentsCollection.doc(component.id);
        batch.set(docRef, component.toMap());
      });
      await batch.commit();
    }
  }

  void _listenToComponents() {
    _componentsCollection.snapshots().listen((snapshot) {
      _components = snapshot.docs.map((doc) => ComponentItem.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
      notifyListeners();
    });
  }

  void _listenToOrders() {
    _ordersCollection.orderBy('date', descending: true).snapshots().listen((snapshot) {
      _orders = snapshot.docs.map((doc) => Order.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList();
      notifyListeners();
    });
  }

  Future<void> addOrder(Order newOrder) async {
    await _ordersCollection.add(newOrder.toMap());
  }

  Future<void> produce(int amount) async {
    for (var component in _components) {
      final newQty = component.qty - (component.perProduct * amount);
      await _componentsCollection.doc(component.id).update({'qty': newQty});
    }
  }

  Future<void> restock(ComponentItem component, int amount) async {
    final newQty = component.qty + amount;
    await _componentsCollection.doc(component.id).update({'qty': newQty});
  }

  Future<void> removeStock(ComponentItem component, int amount) async {
    final newQty = component.qty - amount;
    await _componentsCollection.doc(component.id).update({'qty': newQty});
  }

  Future<void> updateThresholds(ComponentItem component, int newReorder, int newCritical) async {
    await _componentsCollection.doc(component.id).update({
      'reorder': newReorder,
      'critical': newCritical,
    });
  }

  List<ComponentItem> _getInitialData() {
    return [
      ComponentItem(id: 'karabin', name: 'Карабин', qty: 1200, unit: 'шт', perProduct: 2, reorder: 600, critical: 300),
      ComponentItem(id: 'listovka', name: 'Листовка', qty: 600, unit: 'шт', perProduct: 1, reorder: 360, critical: 150),
      ComponentItem(id: 'paket', name: 'Пакет', qty: 700, unit: 'шт', perProduct: 1, reorder: 360, critical: 150),
      ComponentItem(id: 'skotch', name: 'Скотч', qty: 10, unit: 'рулон', perProduct: 0, reorder: 5, critical: 2),
      ComponentItem(id: 'korobka', name: 'Коробка', qty: 80, unit: 'шт', perProduct: 0, reorder: 50, critical: 20),
    ];
  }
}