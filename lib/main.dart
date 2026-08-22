import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/vehicle_provider.dart';
import 'screens/vehicle_list_screen.dart';

void main() {
  runApp(const GarageApp());
}

class GarageApp extends StatelessWidget {
  const GarageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => VehicleProvider()..fetchVehicles(),
      child: MaterialApp(
        title: 'Garage Vincent Parrot',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primarySwatch: Colors.red, useMaterial3: true),
        home: const VehicleListScreen(),
      ),
    );
  }
}
