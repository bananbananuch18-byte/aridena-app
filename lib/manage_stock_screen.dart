import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart';

class ManageStockScreen extends StatelessWidget {
  const ManageStockScreen({super.key});

  // Переименовываем функцию, чтобы название было более общим
  void _showAdjustStockDialog(BuildContext context, ComponentItem component) {
    final controller = TextEditingController();
    final stockManager = context.read<StockManager>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // Меняем заголовок
        title: Text('Изменить запас "${component.name}"'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          // Меняем текст-подсказку
          decoration: const InputDecoration(labelText: 'Количество для изменения'),
        ),
        // --- ЗДЕСЬ ГЛАВНОЕ ИЗМЕНЕНИЕ: ДОБАВЛЯЕМ КНОПКИ ---
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          
          // Новая кнопка "Отнять"
          TextButton(
            onPressed: () {
              final int? amount = int.tryParse(controller.text);
              if (amount != null && amount > 0) {
                // Вызываем новый метод из "мозга"
                stockManager.removeStock(component, amount);
                Navigator.pop(context); // Закрываем окно
              }
            },
            child: const Text('Отнять'),
          ),
          
          // Старая кнопка "Добавить", теперь она называется так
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
        // ----------------------------------------------------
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
              // Иконка теперь больше подходит по смыслу
              trailing: const Icon(Icons.edit_note), 
              // При нажатии вызываем нашу обновленную функцию
              onTap: () => _showAdjustStockDialog(context, component),
            ),
          );
        },
      ),
    );
  }
}