import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/pet_service.dart';

class PetState {
  final List<dynamic> pets;
  final List<dynamic> alerts;
  final bool isLoading;
  final bool isLoaded;
  final String? error;

  const PetState({
    this.pets = const [],
    this.alerts = const [],
    this.isLoading = false,
    this.isLoaded = false,
    this.error,
  });

  PetState copyWith({
    List<dynamic>? pets,
    List<dynamic>? alerts,
    bool? isLoading,
    bool? isLoaded,
    String? error,
  }) {
    return PetState(
      pets: pets ?? this.pets,
      alerts: alerts ?? this.alerts,
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error,
    );
  }
}

final petProvider = StateNotifierProvider<PetNotifier, PetState>((ref) {
  final service = ref.watch(petServiceProvider);
  return PetNotifier(service);
});

class PetNotifier extends StateNotifier<PetState> {
  final PetService _service;

  PetNotifier(this._service) : super(const PetState()) {
    loadAll(); // Carregar automaticamente
  }

  Future<void> loadAll() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final pets = await _service.getPets();
      final alerts = await _service.getAlerts();
      state = state.copyWith(
        pets: pets,
        alerts: alerts,
        isLoading: false,
        isLoaded: true,
      );
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
        isLoading: false,
        isLoaded: true,
      );
    }
  }

  Future<void> loadPets() async {
    try {
      final pets = await _service.getPets();
      state = state.copyWith(pets: pets);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> loadAlerts() async {
    try {
      final alerts = await _service.getAlerts();
      state = state.copyWith(alerts: alerts);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> createPet({
    required String name,
    String? breed,
    String? color,
    String? notes,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final pet = await _service.createPet(
        name: name, breed: breed, color: color, notes: notes,
      );
      state = state.copyWith(
        pets: [...state.pets, pet],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> updatePet(String petId, {
    String? name, String? breed, String? color, String? notes,
  }) async {
    try {
      await _service.updatePet(petId, name: name, breed: breed, color: color, notes: notes);
      await loadPets();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deletePet(String petId) async {
    try {
      await _service.deletePet(petId);
      state = state.copyWith(pets: state.pets.where((p) => p['id'] != petId).toList());
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> createAlert({
    required String petId,
    required double latitude,
    required double longitude,
    String? message,
  }) async {
    try {
      await _service.createAlert(
        petId: petId, latitude: latitude, longitude: longitude, message: message,
      );
      await loadAlerts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> cancelAlert(String alertId) async {
    try {
      await _service.cancelAlert(alertId);
      await loadAlerts();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}
