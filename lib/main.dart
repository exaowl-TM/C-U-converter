import 'package:flutter/material.dart';

import 'screens/currency.dart';
import 'screens/unit.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  static const List<Widget> _pages = [CurrencyScreen(), UnitScreen()];

  int _selectedIndex = 1;

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'C-U Converter',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: Scaffold(
        appBar: AppBar(title: const Text('C-U Converter'), centerTitle: true),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: IndexedStack(index: _selectedIndex, children: _pages),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onTabSelected,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.currency_exchange),
              label: 'Currency',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.straighten),
              label: 'Units',
            ),
          ],
        ),
      ),
    );
  }
}
