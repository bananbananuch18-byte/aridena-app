import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  final TextEditingController _controller = TextEditingController();

  void _onConfirm() {
    // Считываем значение из поля
    final int? amount = int.tryParse(_controller.text);

    if (amount != null && amount > 0) {
      // Находим наш "мозг" и вызываем у него метод produce
      context.read<StockManager>().produce(amount);
      
      // Показываем сообщение об успехе
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Списаны комплектующие для $amount насадок.'),
          backgroundColor: Colors.green,
        ),
      );

      // Очищаем поле ввода
      _controller.clear();
      
    } else {
      // Показываем сообщение об ошибке
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пожалуйста, введите корректное число.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Производство насадок'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Сколько насадок вы изготовили?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Количество',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontSize: 22),
              // Вызываем списание по нажатию Enter на клавиатуре
              onSubmitted: (_) => _onConfirm(),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              // Вызываем списание по нажатию на кнопку
              onPressed: _onConfirm,
              child: const Text('Подтвердить'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}