import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart';
import 'create_order_screen.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<StockManager>().orders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Журнал Заказов'),
      ),
      body: orders.isEmpty
          ? const Center(child: Text('У вас еще нет ни одного заказа.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text(
                      '${order.componentName} - ${order.quantity} шт.',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Поставщик: ${order.supplier}'),
                    trailing: Text('${order.date.day}.${order.date.month}.${order.date.year}'),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateOrderScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}