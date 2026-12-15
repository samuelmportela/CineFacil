import 'package:flutter/material.dart';

import '../features/location/services/location_service.dart';
import '../features/movies/screens/home_screen.dart';
import '../features/tickets/screens/tickets_screen.dart';

/// Navegação em abas da aplicação.
///
/// A tela inicial pode ser substituída nos testes para evitar chamadas de rede.
class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
    Widget? homeScreen,
    LocationService? locationService,
  })  : _homeScreen = homeScreen,
        _locationService = locationService;

  final Widget? _homeScreen;
  final LocationService? _locationService;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      widget._homeScreen ?? HomeScreen(locationService: widget._locationService),
      const TicketsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.movie),
            label: 'Em Cartaz',
            tooltip: 'Aba Em Cartaz',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Ingressos',
            tooltip: 'Aba Meus Ingressos',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue[900],
        onTap: _onItemTapped,
      ),
    );
  }
}
