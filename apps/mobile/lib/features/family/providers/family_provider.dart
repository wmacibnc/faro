import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/family_service.dart';

class FamilyState {
  final List<dynamic> families;
  final bool isLoading;
  final bool isLoaded;
  final String? error;
  final String? inviteCode;

  const FamilyState({
    this.families = const [],
    this.isLoading = false,
    this.isLoaded = false,
    this.error,
    this.inviteCode,
  });

  FamilyState copyWith({
    List<dynamic>? families,
    bool? isLoading,
    bool? isLoaded,
    String? error,
    String? inviteCode,
  }) {
    return FamilyState(
      families: families ?? this.families,
      isLoading: isLoading ?? this.isLoading,
      isLoaded: isLoaded ?? this.isLoaded,
      error: error,
      inviteCode: inviteCode ?? this.inviteCode,
    );
  }
}

final familyProvider = StateNotifierProvider<FamilyNotifier, FamilyState>((ref) {
  final service = ref.watch(familyServiceProvider);
  return FamilyNotifier(service);
});

class FamilyNotifier extends StateNotifier<FamilyState> {
  final FamilyService _service;

  FamilyNotifier(this._service) : super(const FamilyState()) {
    loadFamilies();
  }

  Future<void> loadFamilies() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final families = await _service.getFamilies();
      state = state.copyWith(families: families, isLoading: false, isLoaded: true);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false, isLoaded: true);
    }
  }

  Future<void> createFamily(String name) async {
    state = state.copyWith(isLoading: true);
    try {
      final family = await _service.createFamily(name);
      state = state.copyWith(families: [...state.families, family], isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> updateFamily(String familyId, String name) async {
    try {
      await _service.updateFamily(familyId, name);
      await loadFamilies();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> generateInviteCode() async {
    if (state.families.isEmpty) return;
    final familyId = state.families[0]['id'];
    try {
      final result = await _service.generateInviteCode(familyId);
      state = state.copyWith(inviteCode: result['code']);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> joinFamily(String code) async {
    state = state.copyWith(isLoading: true);
    try {
      await _service.joinFamily(code);
      await loadFamilies();
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> removeMember(String familyId, String memberId) async {
    try {
      await _service.removeMember(familyId, memberId);
      await loadFamilies();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  void clearInviteCode() {
    state = state.copyWith(inviteCode: null);
  }
}
