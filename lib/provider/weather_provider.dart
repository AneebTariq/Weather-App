import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../model/weather_model.dart';
import '../service/weather_service.dart';

enum WeatherState { initial, loading, success, error }

class WeatherProvider extends ChangeNotifier {
  // ── State ─────────────────────────────────────────────────────────────────
  WeatherState _state     = WeatherState.initial;
  WeatherData? _data;
  String       _location  = '';
  String       _errorMsg  = '';
  bool         _searching = false;
  List<LocationResult> _searchResults = [];

  // ── Getters ───────────────────────────────────────────────────────────────
  WeatherState         get state         => _state;
  WeatherData?         get data          => _data;
  String               get location      => _location;
  String               get errorMsg      => _errorMsg;
  bool                 get isSearching   => _searching;
  List<LocationResult> get searchResults => _searchResults;
  bool                 get isLoading     => _state == WeatherState.loading;
  bool                 get hasData       => _state == WeatherState.success && _data != null;
  bool                 get hasError      => _state == WeatherState.error;

  // ── Initialise ────────────────────────────────────────────────────────────
  Future<void> initialize() async {
    _state = WeatherState.loading;
    notifyListeners();

    try {
      final permission = await _resolvePermission();
      if (!permission) {
        await _loadCity('London', 51.5074, -0.1278);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );

      String cityName = 'Current Location';
      try {
        final marks = await placemarkFromCoordinates(
            position.latitude, position.longitude);
        if (marks.isNotEmpty) {
          cityName = marks.first.locality ??
              marks.first.administrativeArea ??
              'Current Location';
        }
      } catch (_) {}

      await _loadCity(cityName, position.latitude, position.longitude);
    } catch (e) {
      await _loadCity('London', 51.5074, -0.1278);
    }
  }

  // ── Load a named city ─────────────────────────────────────────────────────
  Future<void> _loadCity(String name, double lat, double lon) async {
    _location = name;
    _state    = WeatherState.loading;
    notifyListeners();

    try {
      _data  = await WeatherService.instance.getWeather(latitude: lat, longitude: lon);
      _state = WeatherState.success;
    } catch (e) {
      _errorMsg = e.toString();
      _state    = WeatherState.error;
    }
    notifyListeners();
  }

  // ── Select a location from search ─────────────────────────────────────────
  Future<void> selectLocation(LocationResult result) async {
    _searching      = false;
    _searchResults  = [];
    await _loadCity(result.name, result.latitude, result.longitude);
  }

  // ── Search ────────────────────────────────────────────────────────────────
  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }
    try {
      _searchResults = await WeatherService.instance.searchLocations(query);
    } catch (_) {
      _searchResults = [];
    }
    notifyListeners();
  }

  void openSearch()  { _searching = true;  _searchResults = []; notifyListeners(); }
  void closeSearch() { _searching = false; _searchResults = []; notifyListeners(); }

  // ── Refresh ───────────────────────────────────────────────────────────────
  Future<void> refresh() async {
    if (_data == null) { await initialize(); return; }
    _state = WeatherState.loading;
    notifyListeners();
    try {
      _data  = await WeatherService.instance.getWeather(
          latitude: _data!.latitude, longitude: _data!.longitude);
      _state = WeatherState.success;
    } catch (e) {
      _errorMsg = e.toString();
      _state    = WeatherState.error;
    }
    notifyListeners();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Future<bool> _resolvePermission() async {
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return false;

    LocationPermission p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) {
      p = await Geolocator.requestPermission();
    }
    return p != LocationPermission.denied &&
           p != LocationPermission.deniedForever;
  }
}
