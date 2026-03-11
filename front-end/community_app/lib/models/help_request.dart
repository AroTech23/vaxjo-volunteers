/// Model representing a single help request in the Community Help app.
class HelpRequest {
  final String id;
  final String title;
  final String description;
  final String category;
  final String location;
  final String status; // 'open' | 'accepted' | 'completed'
  final String requesterId;
  final String? volunteerId;
  final DateTime createdAt;

  const HelpRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.status,
    required this.requesterId,
    this.volunteerId,
    required this.createdAt,
  });

  /// Creates a [HelpRequest] from a Supabase row (Map<String, dynamic>).
  factory HelpRequest.fromMap(Map<String, dynamic> map) {
    return HelpRequest(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      location: map['location'] as String,
      status: map['status'] as String,
      requesterId: map['requester_id'] as String,
      volunteerId: map['volunteer_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Converts this [HelpRequest] to a map suitable for inserting into Supabase.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'status': status,
      'requester_id': requesterId,
      if (volunteerId != null) 'volunteer_id': volunteerId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Returns a copy of this request with updated fields.
  ///
  /// To explicitly clear [volunteerId] (set it to `null`), pass
  /// [clearVolunteerId] as `true`.  If [volunteerId] is supplied it takes
  /// precedence over [clearVolunteerId].
  HelpRequest copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? location,
    String? status,
    String? requesterId,
    String? volunteerId,
    bool clearVolunteerId = false,
    DateTime? createdAt,
  }) {
    return HelpRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      status: status ?? this.status,
      requesterId: requesterId ?? this.requesterId,
      volunteerId: volunteerId ?? (clearVolunteerId ? null : this.volunteerId),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'HelpRequest(id: $id, title: $title, status: $status)';
}
