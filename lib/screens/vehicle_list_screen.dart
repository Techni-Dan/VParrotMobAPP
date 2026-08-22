import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

//import '../models/vehicle.dart';
import '../providers/vehicle_provider.dart';
import '../screens/vehicle_detail_screen.dart';
import '../utils/formatters.dart';

class VehicleListScreen extends StatelessWidget {
  const VehicleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Garage Vincent Parrot'),
        backgroundColor: Colors.redAccent,
        foregroundColor: Colors.white,
      ),
      body: Consumer<VehicleProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Text(
                '❌ ${provider.errorMessage}',
                textAlign: TextAlign.center,
              ),
            );
          }

          return Column(
            children: [
              // 1. Zone des filtres
              Container(
                padding: const EdgeInsets.all(12.0),
                color: Colors.redAccent.withOpacity(0.05),
                child: Column(
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        hintText: 'Rechercher par modèle ou marque...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: provider.searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () => provider.setSearchQuery(''),
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 10,
                        ),
                      ),
                      onChanged: (value) => provider.setSearchQuery(value),
                    ),
                    const SizedBox(height: 8),

                    ExpansionTile(
                      title: const Text(
                        'Filtres avancés',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      iconColor: Colors.redAccent,
                      collapsedIconColor: Colors.redAccent,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 4.0,
                          ),
                          child: Column(
                            children: [
                              // Filtre Prix Max
                              Row(
                                children: [
                                  SizedBox(
                                    width: 130,
                                    child: Text(
                                      'Prix Max: ${formatPrice(provider.maxPrice)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Slider(
                                      value: provider.maxPrice,
                                      min: 0,
                                      max: provider.highestPriceFound,
                                      activeColor: Colors.redAccent,
                                      onChanged: (val) => provider.setMaxPrice(
                                        (val / 10000).round() * 10000,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Filtre Kilométrage Max
                              Row(
                                children: [
                                  SizedBox(
                                    width: 130,
                                    child: Text(
                                      'Km Max: ${provider.maxMileage.toInt()} km',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Slider(
                                      value: provider.maxMileage,
                                      min: 0,
                                      max: provider.highestMileageFound,
                                      activeColor: Colors.redAccent,
                                      onChanged: (val) =>
                                          provider.setMaxMileage(
                                            (val / 5000).round() * 5000,
                                          ),
                                    ),
                                  ),
                                ],
                              ),

                              // Filtre Année Min
                              Row(
                                children: [
                                  SizedBox(
                                    width: 130,
                                    child: Text(
                                      'Année Min: ${provider.minYear}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Slider(
                                      value: provider.minYear.toDouble(),
                                      min: provider.lowestYearFound.toDouble(),
                                      max: DateTime.now().year.toDouble(),
                                      divisions:
                                          DateTime.now().year -
                                                  provider.lowestYearFound >
                                              0
                                          ? DateTime.now().year -
                                                provider.lowestYearFound
                                          : 1,
                                      activeColor: Colors.redAccent,
                                      onChanged: (val) =>
                                          provider.setMinYear(val.toInt()),
                                    ),
                                  ),
                                ],
                              ),

                              // Sélection Carburant
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Carburant:',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  DropdownButton<String>(
                                    value: provider.selectedFuel,
                                    items: provider.availableFuels.map((fuel) {
                                      return DropdownMenuItem(
                                        value: fuel,
                                        child: Text(fuel),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        provider.setSelectedFuel(val);
                                      }
                                    },
                                  ),
                                ],
                              ),

                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text(
                                    'Réinitialiser les filtres',
                                  ),
                                  onPressed: () => provider.resetFilters(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. Nombre de résultats
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${provider.vehicles.length} véhicule(s) trouvé(s)',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              // 3. Liste des véhicules
              Expanded(
                child: provider.vehicles.isEmpty
                    ? const Center(
                        child: Text(
                          'Aucun véhicule ne correspond aux critères.',
                        ),
                      )
                    : ListView.builder(
                        itemCount: provider.vehicles.length,
                        itemBuilder: (context, index) {
                          final vehicle = provider.vehicles[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: ListTile(
                                leading: vehicle.imagesUrl.isNotEmpty
                                    ? Image.network(
                                        vehicle.imagesUrl.first,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                const Icon(
                                                  Icons.directions_car,
                                                  size: 40,
                                                ),
                                      )
                                    : const Icon(
                                        Icons.directions_car,
                                        size: 40,
                                      ),
                                title: Text(
                                  vehicle.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${vehicle.year} • ${vehicle.mileage} km • ${vehicle.fuel}',
                                ),
                                trailing: Text(
                                  formatPrice(vehicle.price),
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VehicleDetailScreen(vehicle: vehicle),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
