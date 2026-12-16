import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

@immutable
class Trip {
  const Trip({
    required this.id,
    required this.organizerId,
    required this.title,
    this.slug,
    this.description,
    required this.destination,
    this.state,
    this.category,
    this.durationDays = 1,
    this.durationNights = 0,
    required this.basePrice,
    this.currency = 'INR',
    this.difficulty,
    this.status = 'draft',
    this.coverImageUrl,
    this.highlights = const <String>[],
    this.inclusions = const <String>[],
    this.exclusions = const <String>[],
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String,
      organizerId: json['organizer_id'] as String,
      title: json['title'] as String,
      slug: json['slug'] as String?,
      description: json['description'] as String?,
      destination: json['destination'] as String,
      state: json['state'] as String?,
      category: json['category'] as String?,
      durationDays: json['duration_days'] == null ? 1 : (json['duration_days'] as num).toInt(),
      durationNights: json['duration_nights'] == null ? 0 : (json['duration_nights'] as num).toInt(),
      basePrice: (json['base_price'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'INR',
      difficulty: json['difficulty'] as String?,
      status: json['status'] as String? ?? 'draft',
      coverImageUrl: json['cover_image_url'] as String?,
      highlights: json['highlights'] == null ? const <String>[] : List<String>.unmodifiable(json['highlights'] as List<dynamic>),
      inclusions: json['inclusions'] == null ? const <String>[] : List<String>.unmodifiable(json['inclusions'] as List<dynamic>),
      exclusions: json['exclusions'] == null ? const <String>[] : List<String>.unmodifiable(json['exclusions'] as List<dynamic>),
      ratingAvg: json['avg_rating'] == null ? 0.0 : (json['avg_rating'] as num).toDouble(),
      ratingCount: json['review_count'] == null ? 0 : (json['review_count'] as num).toInt(),
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null ? null : DateTime.parse(json['updated_at'] as String),
    );
  }

  final String id;
  final String organizerId;
  final String title;
  final String? slug;
  final String? description;
  final String destination;
  final String? state;
  final String? category;
  final int durationDays;
  final int durationNights;
  final double basePrice;
  final String currency;
  final String? difficulty;
  final String status;
  final String? coverImageUrl;
  final List<String> highlights;
  final List<String> inclusions;
  final List<String> exclusions;
  final double ratingAvg;
  final int ratingCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'organizer_id': organizerId,
      'title': title,
      'slug': slug,
      'description': description,
      'destination': destination,
      'state': state,
      'category': category,
      'duration_days': durationDays,
      'duration_nights': durationNights,
      'base_price': basePrice,
      'currency': currency,
      'difficulty': difficulty,
      'status': status,
      'cover_image_url': coverImageUrl,
      'highlights': highlights,
      'inclusions': inclusions,
      'exclusions': exclusions,
      'avg_rating': ratingAvg,
      'review_count': ratingCount,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  Trip copyWith({
    String? id,
    String? organizerId,
    String? title,
    ValueGetter<String?>? slug,
    ValueGetter<String?>? description,
    String? destination,
    ValueGetter<String?>? state,
    ValueGetter<String?>? category,
    int? durationDays,
    int? durationNights,
    double? basePrice,
    String? currency,
    ValueGetter<String?>? difficulty,
    String? status,
    ValueGetter<String?>? coverImageUrl,
    List<String>? highlights,
    List<String>? inclusions,
    List<String>? exclusions,
    double? ratingAvg,
    int? ratingCount,
    ValueGetter<DateTime?>? createdAt,
    ValueGetter<DateTime?>? updatedAt,
  }) {
    return Trip(
      id: id ?? this.id,
      organizerId: organizerId ?? this.organizerId,
      title: title ?? this.title,
      slug: slug != null ? slug() : this.slug,
      description: description != null ? description() : this.description,
      destination: destination ?? this.destination,
      state: state != null ? state() : this.state,
      category: category != null ? category() : this.category,
      durationDays: durationDays ?? this.durationDays,
      durationNights: durationNights ?? this.durationNights,
      basePrice: basePrice ?? this.basePrice,
      currency: currency ?? this.currency,
      difficulty: difficulty != null ? difficulty() : this.difficulty,
      status: status ?? this.status,
      coverImageUrl: coverImageUrl != null ? coverImageUrl() : this.coverImageUrl,
      highlights: highlights ?? this.highlights,
      inclusions: inclusions ?? this.inclusions,
      exclusions: exclusions ?? this.exclusions,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
      updatedAt: updatedAt != null ? updatedAt() : this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Trip &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.organizerId == organizerId &&
            other.title == title &&
            other.slug == slug &&
            other.description == description &&
            other.destination == destination &&
            other.state == state &&
            other.category == category &&
            other.durationDays == durationDays &&
            other.durationNights == durationNights &&
            other.basePrice == basePrice &&
            other.currency == currency &&
            other.difficulty == difficulty &&
            other.status == status &&
            other.coverImageUrl == coverImageUrl &&
            const DeepCollectionEquality().equals(other.highlights, highlights) &&
            const DeepCollectionEquality().equals(other.inclusions, inclusions) &&
            const DeepCollectionEquality().equals(other.exclusions, exclusions) &&
            other.ratingAvg == ratingAvg &&
            other.ratingCount == ratingCount &&
            other.createdAt == createdAt &&
            other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        organizerId,
        title,
        slug,
        description,
        destination,
        state,
        category,
        durationDays,
        durationNights,
        basePrice,
        currency,
        difficulty,
        status,
        coverImageUrl,
        const DeepCollectionEquality().hash(highlights),
        const DeepCollectionEquality().hash(inclusions),
        const DeepCollectionEquality().hash(exclusions),
        ratingAvg,
        ratingCount,
        createdAt,
        updatedAt,
      ]);
}
