
class Category {
  final String? id;
  final String name;
  final String icon;
  final String colorHex;

  Category({
    this.id,
    required this.name,
    required this.icon,
    required this.colorHex,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color_hex': colorHex,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String?,
      name: map['name'] as String,
      icon: map['icon'] as String,
      colorHex: map['color_hex'] as String,
    );
  }


  static List<Category> get defaults => [
    Category(id: 'food', name: 'Yiyecek & İçecek', icon: '🍔', colorHex: '#E24B4A'),
    Category(id: 'transport', name: 'Ulaşım', icon: '🚌', colorHex: '#378ADD'),
    Category(id: 'shopping', name: 'Alışveriş', icon: '🛍️', colorHex: '#7F77DD'),
    Category(id: 'bills', name: 'Faturalar', icon: '📄', colorHex: '#BA7517'),
    Category(id: 'health', name: 'Sağlık', icon: '💊', colorHex: '#1D9E75'),
    Category(id: 'entertainment', name: 'Eğlence', icon: '🎬', colorHex: '#D4537E'),
    Category(id: 'education', name: 'Eğitim', icon: '📚', colorHex: '#0F6E56'),
    Category(id: 'other', name: 'Diğer', icon: '📦', colorHex: '#888780'),
  ];
}
