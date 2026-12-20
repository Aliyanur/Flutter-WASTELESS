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

class WasteData {
  const WasteData({
    this.name = 'Eco explorer',
    this.avatarPath,
    this.records = const [],
    this.favorites = const [],
    this.rewards = const {},
  });
  final String name;
  final String? avatarPath;
  final List<WasteRecord> records;
  final List<String> favorites;
  final Map<String, int> rewards;
  int get points =>
      records.fold(0, (sum, r) => sum + r.points) +
      rewards.values.fold(0, (sum, value) => sum + value);
  WasteData copy({
    String? name,
    String? avatarPath,
    bool removeAvatar = false,
    List<WasteRecord>? records,
    List<String>? favorites,
    Map<String, int>? rewards,
  }) => WasteData(
    name: name ?? this.name,
    avatarPath: removeAvatar ? null : avatarPath ?? this.avatarPath,
    records: records ?? this.records,
    favorites: favorites ?? this.favorites,
    rewards: rewards ?? this.rewards,
  );
  String encode() => jsonEncode({
    'name': name,
    'avatarPath': avatarPath,
    'records': records.map((r) => r.toJson()).toList(),
    'favorites': favorites,
    'rewards': rewards,
  });
  factory WasteData.decode(String value) {
    final j = jsonDecode(value) as Map<String, dynamic>;
    return WasteData(
      name: j['name'] as String,
      avatarPath: j['avatarPath'] as String?,
      records: (j['records'] as List)
          .map((r) => WasteRecord.fromJson(r as Map<String, dynamic>))
          .toList(),
      favorites: List<String>.from(j['favorites'] as List),
      rewards: Map<String, int>.from(j['rewards'] as Map),
    );
  }
}
