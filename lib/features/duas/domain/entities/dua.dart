/// Domain entity representing a single Islamic supplication (dua).
class Dua {
  const Dua({
    required this.id,
    required this.arabic,
    required this.translation,
    this.title,
    this.transliteration,
    this.reference,
    this.sourceType,
    this.collection,
    this.authenticity,
    this.category,
    this.tags = const [],
  });

  final String id;
  final String? title;
  final String arabic;
  final String translation;
  final String? transliteration;
  final String? reference;
  final String? sourceType;
  final String? collection;
  final String? authenticity;
  final String? category;
  final List<String> tags;

  /// Human-friendly display title, falling back to category or reference when omitted.
  String get displayTitle => title ?? category ?? 'Supplication';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dua && runtimeType == other.runtimeType && id == other.id);

  @override
  int get hashCode => id.hashCode;
}
