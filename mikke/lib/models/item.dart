class Item {
  Item({
    this.id,
    required this.name,
    required this.location,
    required this.memo,
    this.itemImagePath,
    this.locationImagePath,
    this.categoryId,
    required this.searchCount,
    required this.notFoundFlag,
    required this.createdAt,
    required this.updatedAt,
    this.confirmedAt,
  });

  final int? id;
  final String name;
  final String location;
  final String memo;
  final String? itemImagePath;
  final String? locationImagePath;
  final int? categoryId;
  final int searchCount;
  final bool notFoundFlag;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? confirmedAt;

  Item copyWith({
    int? id,
    String? name,
    String? location,
    String? memo,
    String? itemImagePath,
    String? locationImagePath,
    int? categoryId,
    bool clearCategory = false,
    int? searchCount,
    bool? notFoundFlag,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? confirmedAt,
    bool clearConfirmedAt = false,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      memo: memo ?? this.memo,
      itemImagePath: itemImagePath ?? this.itemImagePath,
      locationImagePath: locationImagePath ?? this.locationImagePath,
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      searchCount: searchCount ?? this.searchCount,
      notFoundFlag: notFoundFlag ?? this.notFoundFlag,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      confirmedAt: clearConfirmedAt ? null : confirmedAt ?? this.confirmedAt,
    );
  }

  factory Item.fromMap(Map<String, Object?> map) {
    return Item(
      id: map['id'] as int?,
      name: map['name'] as String,
      location: map['location'] as String? ?? '',
      memo: map['memo'] as String? ?? '',
      itemImagePath: map['item_image_path'] as String?,
      locationImagePath: map['location_image_path'] as String?,
      categoryId: map['category_id'] as int?,
      searchCount: map['search_count'] as int? ?? 0,
      notFoundFlag: (map['not_found_flag'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      confirmedAt: map['confirmed_at'] == null ? null : DateTime.parse(map['confirmed_at'] as String),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'memo': memo,
      'item_image_path': itemImagePath,
      'location_image_path': locationImagePath,
      'category_id': categoryId,
      'search_count': searchCount,
      'not_found_flag': notFoundFlag ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'confirmed_at': confirmedAt?.toIso8601String(),
    };
  }
}
