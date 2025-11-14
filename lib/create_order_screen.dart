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
  DateTime _selectedDate = DateTime.now();

  Future<void> _presentDatePicker() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _saveOrder() {
    final int? quantity = int.tryParse(_quantityController.text);
    if (_selectedComponent != null && _supplierController.text.isNotEmpty && quantity != null && quantity > 0) {
      // При создании заказа ID не нужен, Firebase его сгенерирует сам
      final newOrder = Order(
        id: '', // ID будет присвоен Firebase
        componentName: _selectedComponent!.name,
        supplier: _supplierController.text,
        quantity: quantity,
        date: _selectedDate,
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
        child: SingleChildScrollView( // Добавляем прокрутку на случай маленьких экранов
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
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Дата заказа: ${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    IconButton(
                      icon: const Icon(Icons.calendar_month_outlined),
                      onPressed: _presentDatePicker,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveOrder,
                child: const Text('Сохранить заказ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}