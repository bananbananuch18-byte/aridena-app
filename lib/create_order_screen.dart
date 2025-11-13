import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});
  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  ComponentItem? _selectedComponent;
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  void _saveOrder() {
    final int? quantity = int.tryParse(_quantityController.text);
    if (_selectedComponent != null && _supplierController.text.isNotEmpty && quantity != null && quantity > 0) {
      final newOrder = Order(
        componentName: _selectedComponent!.name,
        supplier: _supplierController.text,
        quantity: quantity,
        date: DateTime.now(),
      );
      context.read<StockManager>().addOrder(newOrder);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stockManager = context.watch<StockManager>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Новый заказ'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<ComponentItem>(
              value: _selectedComponent,
              hint: const Text('Выберите комплектующее'),
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: stockManager.components.map((ComponentItem c) => DropdownMenuItem<ComponentItem>(value: c, child: Text(c.name))).toList(),
              onChanged: (ComponentItem? val) => setState(() => _selectedComponent = val),
            ),
            const SizedBox(height: 20),
            TextField(controller: _supplierController, decoration: const InputDecoration(labelText: 'Поставщик', border: OutlineInputBorder())),
            const SizedBox(height: 20),
            TextField(controller: _quantityController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Количество', border: OutlineInputBorder())),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveOrder,
              child: const Text('Сохранить заказ'),
            ),
          ],
        ),
      ),
    );
  }
}