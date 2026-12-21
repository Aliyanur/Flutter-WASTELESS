import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/waste_data.dart';
import 'preferences_provider.dart';

/// Даёт экранам доступ к локальному профилю, записям и наградам.
final wasteProvider = NotifierProvider<WasteStore, WasteData>(WasteStore.new);

/// Изменяет пользовательские данные и сохраняет их в SharedPreferences.
class WasteStore extends Notifier<WasteData> {
  @override
  WasteData build() {
    final raw = ref.watch(preferencesProvider).getString('wasteData');
    if (raw == null) return const WasteData();
    return WasteData.decode(raw);
  }

  /// Записывает новое состояние; обновляет интерфейс только после сохранения.
  Future<void> _save(WasteData data) async {
    final ok = await ref
        .read(preferencesProvider)
        .setString('wasteData', data.encode());
    if (!ok) throw StateError('Could not save local data');
    state = data;
  }

  Future<void> add(WasteRecord record) =>
      _save(state.copy(records: [record, ...state.records]));
  Future<void> remove(String id) => _save(
    state.copy(records: state.records.where((r) => r.id != id).toList()),
  );
  Future<void> rename(String name) => _save(state.copy(name: name));
  Future<void> updateProfile({
    required String name,
    required String bio,
    required String location,
    required String contact,
  }) => _save(
    state.copy(name: name, bio: bio, location: location, contact: contact),
  );
  Future<void> setAvatar(String? path) =>
      _save(state.copy(avatarPath: path, removeAvatar: path == null));
  Future<void> favorite(String id) => _save(
    state.copy(
      favorites: state.favorites.contains(id)
          ? state.favorites.where((f) => f != id).toList()
          : [...state.favorites, id],
    ),
  );
  Future<void> reward(String key, int points) async {
    if (state.rewards.containsKey(key)) return;
    await _save(state.copy(rewards: {...state.rewards, key: points}));
  }

  Future<void> completeIdea(String id) => state.completedIdeas.contains(id)
      ? Future.value()
      : _save(state.copy(completedIdeas: [...state.completedIdeas, id]));
}
