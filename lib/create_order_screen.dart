import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});
  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  // --- НАШИ ИЗМЕНЕНИЯ ---
  ComponentItem? _selectedComponent;
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  
  // 1. Переменная для хранения выбранной даты.
  //    По умолчанию она пустая, но мы установим ее на сегодняшнюю дату.
  DateTime _selectedDate = DateTime.now();

  // 2. Функция, которая показывает календарь
  Future<void> _presentDatePicker() async {
    final now = DateTime.now();
    // `showDatePicker` - это стандартная функция Flutter, которая показывает красивый календарь
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now, // Начальная дата в календаре - сегодня
      firstDate: DateTime(now.year - 5), // Можно выбрать дату до 5 лет назад
      lastDate: now, // Нельзя выбрать дату в будущем
    );

    // Если пользователь выбрал дату и нажал "ОК"
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }
  // -------------------------

  void _saveOrder() {
    final int? quantity = int.tryParse(_quantityController.text);
    // 4. Проверяем, что дата выбрана (хотя она у нас всегда выбрана)
    if (_selectedComponent != null && _supplierController.text.isNotEmpty && quantity != null && quantity > 0) {
      final newOrder = Order(
        componentName: _selectedComponent!.name,
        supplier: _supplierController.text,
        quantity: quantity,
        // --- ИСПОЛЬЗУЕМ ВЫБРАННУЮ ДАТУ ---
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

            // --- 3. НАШ НОВЫЙ ВИДЖЕТ ДЛЯ ОТОБРАЖЕНИЯ ДАТЫ ---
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
                    // Показываем дату в формате "дд.мм.гггг"
                    'Дата заказа: ${_selectedDate.day}.${_selectedDate.month}.${_selectedDate.year}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_month_outlined),
                    onPressed: _presentDatePicker, // При нажатии вызываем календарь
                  ),
                ],
              ),
            ),
            // ---------------------------------------------
            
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