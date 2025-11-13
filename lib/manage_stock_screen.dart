// Файл lib/manage_stock_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart';

class ManageStockScreen extends StatelessWidget {
  const ManageStockScreen({super.key});

  void _showAddStockDialog(BuildContext context, ComponentItem component) {
    final controller = TextEditingController();
    final stockManager = context.read<StockManager>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Пополнить запас "${component.name}"'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Количество для добавления'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () {
              final int? amount = int.tryParse(controller.text);
              if (amount != null && amount > 0) {
                stockManager.restock(component, amount);
                Navigator.pop(context);
              }
            },
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final components = context.watch<StockManager>().components;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Управление запасами'),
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
              subtitle: Text('Текущий остаток: ${component.qty} ${component.unit}'),
              trailing: const Icon(Icons.add_circle_outline),
              onTap: () => _showAddStockDialog(context, component),
            ),
          );
        },
      ),
    );
  }
}