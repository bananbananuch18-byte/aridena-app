import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  // --- ВОЗВРАЩАЕМ НАШУ ФУНКЦИЮ ОПРЕДЕЛЕНИЯ ЦВЕТА ---
  Color _getLevelColor(ComponentItem component) {
    if (component.qty <= component.critical) {
      return Colors.red.shade600;
    }
    if (component.qty <= component.reorder) {
      return Colors.orange.shade700;
    }
    return Colors.green.shade600;
  }
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final stockManager = context.watch<StockManager>();
    final components = stockManager.components;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Склад'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: components.length,
        itemBuilder: (context, index) {
          final component = components[index];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              title: Text(component.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Остаток: ${component.qty} ${component.unit}'),
              // --- ДОБАВЛЯЕМ ИНДИКАТОР В КОНЕЦ СТРОКИ ---
              trailing: Icon(
                Icons.circle,
                color: _getLevelColor(component),
              ),
            ),
          );
        },
      ),
    );
  }
}