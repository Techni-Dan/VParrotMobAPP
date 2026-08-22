import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../models/vehicle.dart'; // Ajuste l'import selon ta structure

class VehicleProvider extends ChangeNotifier {
  List<Vehicle> _allVehicles = [];
  List<Vehicle> _filteredVehicles = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Filtres
  String _searchQuery = '';
  double _maxPrice = 5000000;
  double _highestPriceFound = 5000000;

  double _maxMileage = 300000;
  double _highestMileageFound = 300000;

  int _minYear = 2000;
  int _lowestYearFound = 2000;

  String _selectedFuel = 'Tous';
  List<String> _availableFuels = ['Tous'];

  // Getters
  List<Vehicle> get vehicles => _filteredVehicles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  double get maxPrice => _maxPrice;
  double get highestPriceFound => _highestPriceFound;

  double get maxMileage => _maxMileage;
  double get highestMileageFound => _highestMileageFound;
  int get minYear => _minYear;
  int get lowestYearFound => _lowestYearFound;
  String get selectedFuel => _selectedFuel;
  List<String> get availableFuels => _availableFuels;

  Future<void> fetchVehicles() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('http://vparrotwebapp.technidan.com/api/vehicules'),
      );

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(response.body);
        _allVehicles = body.map((item) => Vehicle.fromJson(item)).toList();

        if (_allVehicles.isNotEmpty) {
          // Calcul des bornes dynamiques
          _highestPriceFound = _allVehicles
              .map((v) => v.price)
              .reduce((curr, next) => curr > next ? curr : next);
          _maxPrice = _highestPriceFound > 0 ? _highestPriceFound : 5000000;

          _highestMileageFound = _allVehicles
              .map((v) => v.mileage.toDouble())
              .reduce((curr, next) => curr > next ? curr : next);
          _maxMileage = _highestMileageFound > 0
              ? _highestMileageFound
              : 300000;

          _lowestYearFound = _allVehicles
              .map((v) => v.year)
              .reduce((curr, next) => curr < next ? curr : next);
          _minYear = _lowestYearFound;

          // Extraction de la liste unique des carburants
          final fuels = _allVehicles.map((v) => v.fuel).toSet().toList();
          _availableFuels = ['Tous', ...fuels];
        }
        _applyFilters();
      } else {
        _errorMessage = 'Erreur de chargement (Code ${response.statusCode})';
      }
    } catch (e) {
      _errorMessage = 'Impossible de contacter le serveur.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Setters pour les filtres
  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setMaxPrice(double price) {
    _maxPrice = price;
    _applyFilters();
    notifyListeners();
  }

  void setMaxMileage(double mileage) {
    _maxMileage = mileage;
    _applyFilters();
    notifyListeners();
  }

  void setMinYear(int year) {
    _minYear = year;
    _applyFilters();
    notifyListeners();
  }

  void setSelectedFuel(String fuel) {
    _selectedFuel = fuel;
    _applyFilters();
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _maxPrice = _highestPriceFound;
    _maxMileage = _highestMileageFound;
    _minYear = _lowestYearFound;
    _selectedFuel = 'Tous';
    _applyFilters();
    notifyListeners();
  }

  // Application combinée de tous les filtres
  void _applyFilters() {
    _filteredVehicles = _allVehicles.where((v) {
      final matchesQuery = v.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      final matchesPrice = v.price <= _maxPrice;
      final matchesMileage = v.mileage <= _maxMileage;
      final matchesYear = v.year >= _minYear;
      final matchesFuel = _selectedFuel == 'Tous' || v.fuel == _selectedFuel;

      return matchesQuery &&
          matchesPrice &&
          matchesMileage &&
          matchesYear &&
          matchesFuel;
    }).toList();
  }

  // Envoi d'un message pour un véhicule spécifique
  Future<bool> sendContactMessage({
    required int vehicleId,
    required String nom,
    required String prenom,
    required String email,
    required String telephone,
    required String message,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('http://vparrotwebapp.technidan.com/api/contact'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'vehicule_id': vehicleId,
          'nom': nom,
          'prenom': prenom,
          'email': email,
          'telephone': telephone,
          'message': message,
        }),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }
}
