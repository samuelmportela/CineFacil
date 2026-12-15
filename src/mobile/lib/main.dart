import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/location/services/device_location_service.dart';
import 'features/tickets/providers/ticket_provider.dart';
import 'navigation/main_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TicketProvider(),
      child: const CineFacilApp(),
    ),
  );
}

class CineFacilApp extends StatelessWidget {
  const CineFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineFácil',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const MainScreen(locationService: DeviceLocationService()),
    );
  }
}
