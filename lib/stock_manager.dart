import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ComponentItem {
  String name;
  int qty;
  String unit;
  int perProduct;
  int reorder;
  int critical;

  ComponentItem({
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

  factory ComponentItem.fromMap(Map<String, dynamic> map) {
    return ComponentItem( name: map['name'], qty: map['qty'], unit: map['unit'], perProduct: map['perProduct'], reorder: map['reorder'], critical: map['critical'] );
  }
}

class Order {
  final String componentName;
  final String supplier;
  final int quantity;
  final DateTime date;

  Order({
    required this.componentName,
    required this.supplier,
    required this.quantity,
    required this.date,
  });
  
  // --- ВОТ ИСПРАВЛЕННАЯ СТРОКА ---
  Map<String, dynamic> toMap() => {
    'componentName': componentName, 'supplier': supplier, 'quantity': quantity, 'date': date.toIso8601String(),
  };
  // --------------------------------

  factory Order.fromMap(Map<String, dynamic> map) => Order(
    componentName: map['componentName'], supplier: map['supplier'], quantity: map['quantity'], date: DateTime.parse(map['date']),
  );
}

class StockManager extends ChangeNotifier {
  List<ComponentItem> _components = [];
  List<Order> _orders = [];

  List<ComponentItem> get components => _components;
  List<Order> get orders => _orders;

  StockManager() {
    loadData();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedComponents = json.encode(_components.map((item) => item.toMap()).toList());
    await prefs.setString('stock_data', encodedComponents);
    final String encodedOrders = json.encode(_orders.map((item) => item.toMap()).toList());
    await prefs.setString('orders_data', encodedOrders);
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encodedComponents = prefs.getString('stock_data');
    if (encodedComponents != null) {
      final List<dynamic> decodedData = json.decode(encodedComponents);
      _components = decodedData.map((item) => ComponentItem.fromMap(item)).toList();
    } else {
      _components = _getInitialData();
    }
    final String? encodedOrders = prefs.getString('orders_data');
    if (encodedOrders != null) {
      final List<dynamic> decodedData = json.decode(encodedOrders);
      _orders = decodedData.map((item) => Order.fromMap(item)).toList();
    }
    notifyListeners();
  }
  
  void addOrder(Order newOrder) {
    _orders.insert(0, newOrder);
    saveData();
    notifyListeners();
  }

  void produce(int amount) {
    for (var component in _components) {
      component.qty -= component.perProduct * amount;
    }
    saveData();
    notifyListeners();
  }

  void restock(ComponentItem component, int amount) {
    component.qty += amount;
    saveData();
    notifyListeners();
  }

  void removeStock(ComponentItem component, int amount) {
    component.qty -= amount;
    saveData();
    notifyListeners();
  }

  void updateThresholds(ComponentItem component, int newReorder, int newCritical) {
    component.reorder = newReorder;
    component.critical = newCritical;
    saveData();
    notifyListeners();
  }

  List<ComponentItem> _getInitialData() {
    return [
      ComponentItem(name: 'Карабин', qty: 1200, unit: 'шт', perProduct: 2, reorder: 600, critical: 300),
      ComponentItem(name: 'Листовка', qty: 600, unit: 'шт', perProduct: 1, reorder: 360, critical: 150),
      ComponentItem(name: 'Пакет', qty: 700, unit: 'шт', perProduct: 1, reorder: 360, critical: 150),
      ComponentItem(name: 'Скотч', qty: 10, unit: 'рулон', perProduct: 0, reorder: 5, critical: 2),
      ComponentItem(name: 'Коробка', qty: 80, unit: 'шт', perProduct: 0, reorder: 50, critical: 20),
    ];
  }
}