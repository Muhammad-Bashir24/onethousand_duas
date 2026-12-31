import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/dua.dart';

/// Data model for JSON serialization/deserialization of a [Dua].
class DuaModel {
  const DuaModel({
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

  factory DuaModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final arabic = json['arabic'];
    final translation = json['translation'];

    if (id is! String || arabic is! String || translation is! String) {
      throw const ParsingException(
        'Invalid dua JSON entry: expected String fields "id", "arabic", and "translation".',
      );
    }

    final rawTags = json['tags'];
    final tags = rawTags is List
        ? rawTags.whereType<String>().toList(growable: false)
        : const <String>[];

    return DuaModel(
      id: id,
      title: json['title'] as String?,
      arabic: arabic,
      translation: translation,
      transliteration: json['transliteration'] as String?,
      reference: json['reference'] as String?,
      sourceType: json['sourceType'] as String?,
      collection: json['collection'] as String?,
      authenticity: json['authenticity'] as String?,
      category: json['category'] as String?,
      tags: tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        if (title != null) 'title': title,
        'arabic': arabic,
        'translation': translation,
        if (transliteration != null) 'transliteration': transliteration,
        if (reference != null) 'reference': reference,
        if (sourceType != null) 'sourceType': sourceType,
        if (collection != null) 'collection': collection,
        if (authenticity != null) 'authenticity': authenticity,
        if (category != null) 'category': category,
        if (tags.isNotEmpty) 'tags': tags,
      };

  Dua toEntity() => Dua(
        id: id,
        title: title,
        arabic: arabic,
        translation: translation,
        transliteration: transliteration,
        reference: reference,
        sourceType: sourceType,
        collection: collection,
        authenticity: authenticity,
        category: category,
        tags: tags,
      );

  factory DuaModel.fromEntity(Dua entity) => DuaModel(
        id: entity.id,
        title: entity.title,
        arabic: entity.arabic,
        translation: entity.translation,
        transliteration: entity.transliteration,
        reference: entity.reference,
        sourceType: entity.sourceType,
        collection: entity.collection,
        authenticity: entity.authenticity,
        category: entity.category,
        tags: entity.tags,
      );
}
