import 'dart:convert';

const categories = [
  'Plastic',
  'Paper',
  'Glass',
  'Metal',
  'Organic',
  'Textile',
  'Electronics',
  'Other',
];
const actions = ['Reuse', 'Recycle', 'Dispose'];

/// Описывает одно действие с предметом и начисляемые за него баллы.
class WasteRecord {
  const WasteRecord({
    required this.id,
    required this.name,
    required this.category,
    required this.action,
    required this.date,
    this.image,
  });
  final String id, name, category, action;
  final DateTime date;
  final String? image;

  int get points => switch (action) {
    'Reuse' => 15,
    'Recycle' => 10,
    _ => 5,
  };
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'action': action,
    'date': date.toIso8601String(),
    'image': image,
  };
  factory WasteRecord.fromJson(Map<String, dynamic> json) => WasteRecord(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    action: json['action'] as String,
    date: DateTime.parse(json['date'] as String),
    image: json['image'] as String?,
  );
}

/// Содержит локальный профиль, историю, избранное и прогресс пользователя.
class WasteData {
  const WasteData({
    this.name = 'Norai',
    this.bio = '',
    this.location = '',
    this.contact = '',
    this.avatarPath,
    this.records = const [],
    this.favorites = const [],
    this.rewards = const {},
    this.completedIdeas = const [],
  });
  final String name;
  final String bio;
  final String location;
  final String contact;
  final String? avatarPath;
  final List<WasteRecord> records;
  final List<String> favorites;
  final Map<String, int> rewards;
  final List<String> completedIdeas;
  int get points =>
      records.fold(0, (sum, r) => sum + r.points) +
      rewards.values.fold(0, (sum, value) => sum + value);
  WasteData copy({
    String? name,
    String? bio,
    String? location,
    String? contact,
    String? avatarPath,
    bool removeAvatar = false,
    List<WasteRecord>? records,
    List<String>? favorites,
    Map<String, int>? rewards,
    List<String>? completedIdeas,
  }) => WasteData(
    name: name ?? this.name,
    bio: bio ?? this.bio,
    location: location ?? this.location,
    contact: contact ?? this.contact,
    avatarPath: removeAvatar ? null : avatarPath ?? this.avatarPath,
    records: records ?? this.records,
    favorites: favorites ?? this.favorites,
    rewards: rewards ?? this.rewards,
    completedIdeas: completedIdeas ?? this.completedIdeas,
  );
  String encode() => jsonEncode({
    'name': name,
    'bio': bio,
    'location': location,
    'contact': contact,
    'avatarPath': avatarPath,
    'records': records.map((r) => r.toJson()).toList(),
    'favorites': favorites,
    'rewards': rewards,
    'completedIdeas': completedIdeas,
  });

  /// Восстанавливает сохранённые данные, поддерживая старый формат профиля.
  factory WasteData.decode(String value) {
    final j = jsonDecode(value) as Map<String, dynamic>;
    return WasteData(
      name: (j['name'] as String?) == 'Eco explorer'
          ? 'Norai'
          : (j['name'] as String? ?? 'Norai'),
      bio: j['bio'] as String? ?? '',
      location: j['location'] as String? ?? '',
      contact: j['contact'] as String? ?? '',
      avatarPath: j['avatarPath'] as String?,
      records: (j['records'] as List)
          .map((r) => WasteRecord.fromJson(r as Map<String, dynamic>))
          .toList(),
      favorites: List<String>.from(j['favorites'] as List),
      rewards: Map<String, int>.from(j['rewards'] as Map),
      completedIdeas: List<String>.from(j['completedIdeas'] as List? ?? []),
    );
  }
}
