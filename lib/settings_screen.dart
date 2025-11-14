import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Функция, которая будет показывать окно для редактирования
  void _showEditThresholdsDialog(BuildContext context, ComponentItem component) {
    // Контроллеры для полей, заранее заполненные текущими значениями
    final reorderController = TextEditingController(text: component.reorder.toString());
    final criticalController = TextEditingController(text: component.critical.toString());
    final stockManager = context.read<StockManager>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Настроить "${component.name}"'),
        content: Column(
          mainAxisSize: MainAxisSize.min, // Делаем окно компактным
          children: [
            TextField(
              controller: reorderController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Уровень для дозаказа (оранжевый)'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: criticalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Критический уровень (красный)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () {
              final int? newReorder = int.tryParse(reorderController.text);
              final int? newCritical = int.tryParse(criticalController.text);
              if (newReorder != null && newCritical != null) {
                // Вызываем новый метод из "мозга"
                stockManager.updateThresholds(component, newReorder, newCritical);
                Navigator.pop(context); // Закрываем окно
              }
            },
            child: const Text('Сохранить'),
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
        title: const Text('Настройки уровней'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: components.length,
        itemBuilder: (context, index) {
          final component = components[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              title: Text(component.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Дозаказ: ${component.reorder}, Критично: ${component.critical}'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _showEditThresholdsDialog(context, component),
            ),
          );
        },
      ),
    );
  }
}