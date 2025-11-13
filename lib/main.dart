import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'stock_manager.dart'; 
import 'stock_screen.dart'; 
import 'production_screen.dart'; 
import 'manage_stock_screen.dart';
import 'order_history_screen.dart';
import 'settings_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => StockManager(),
      child: const AridenaApp(),
    ),
  );
}

class AridenaApp extends StatelessWidget {
  const AridenaApp({super.key});
  @override
  Widget build(BuildContext context) {
    const Color aridenaCyan = Color(0xFF00D1FF);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: aridenaCyan),
        appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: Colors.black),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: aridenaCyan,
            foregroundColor: Colors.white,
            minimumSize: const Size(280, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5),
            elevation: 5,
            side: BorderSide(color: Colors.white.withOpacity(0.5), width: 1),
          ),
        ),
      ),
      home: const MainMenuScreen(),
    );
  }
}

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- НАШЕ ИЗМЕНЕНИЕ: ОБОРАЧИВАЕМ APPBAR ДЛЯ КОНТРОЛЯ ВЫСОТЫ ---
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80.0), // Увеличиваем высоту верхней панели
        child: AppBar(
          backgroundColor: Colors.white, // Явно задаем фон
          elevation: 1, 
          // --- ОПУСКАЕМ ЛОГОТИП ВНИЗ С ПОМОЩЬЮ КОЛОНКИ ---
          title: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const SizedBox(height: 20), // <-- ВОТ НАШ ОТСТУП СВЕРХУ
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'ARI', 
                    style: TextStyle(color: Color(0xFFF22C2C), fontWeight: FontWeight.bold, fontSize: 40, letterSpacing: 1.5),
                  ),
                  Text(
                    'DEN', 
                    style: TextStyle(color: Color(0xFF00D1FF), fontWeight: FontWeight.bold, fontSize: 40, letterSpacing: 1.5),
                  ),
                ],
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const StockScreen())), icon: const Icon(Icons.inventory_2_outlined), label: const Text('Склад')),
              const SizedBox(height: 20),
              ElevatedButton.icon(onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderHistoryScreen())); }, icon: const Icon(Icons.list_alt_outlined), label: const Text('Заказы')),
              const SizedBox(height: 20),
              ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductionScreen())), icon: const Icon(Icons.precision_manufacturing_outlined), label: const Text('Производство насадок')),
              const SizedBox(height: 20),
              ElevatedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ManageStockScreen())), icon: const Icon(Icons.edit_note_outlined), label: const Text('Управление запасами')),
            ],
          ),
        ),
      ),
    );
  }
}