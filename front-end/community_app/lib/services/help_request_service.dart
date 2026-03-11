import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/help_request.dart';

/// Service layer for the `help_requests` table in Supabase.
///
/// Expected table schema (create this in your Supabase SQL editor):
///
/// ```sql
/// create table public.help_requests (
///   id           uuid primary key default gen_random_uuid(),
///   title        text             not null,
///   description  text             not null,
///   category     text             not null,
///   location     text             not null,
///   status       text             not null default 'open',
///   requester_id uuid             not null references auth.users(id),
///   volunteer_id uuid                      references auth.users(id),
///   created_at   timestamptz      not null default now()
/// );
/// ```
class HelpRequestService {
  /// Singleton instance.
  static final HelpRequestService instance = HelpRequestService._();

  HelpRequestService._();

  SupabaseClient get _client => Supabase.instance.client;

  /// Fetches all open help requests, ordered by newest first.
  Future<List<HelpRequest>> fetchOpenRequests() async {
    final response = await _client
        .from('help_requests')
        .select()
        .eq('status', 'open')
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((row) => HelpRequest.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  /// Creates a new help request with status = 'open'.
  ///
  /// [requesterId] should come from [AuthService.currentUserId].
  Future<HelpRequest> createRequest({
    required String title,
    required String description,
    required String category,
    required String location,
    required String requesterId,
  }) async {
    final response = await _client
        .from('help_requests')
        .insert({
          'title': title,
          'description': description,
          'category': category,
          'location': location,
          'status': 'open',
          'requester_id': requesterId,
        })
        .select()
        .single();

    return HelpRequest.fromMap(response as Map<String, dynamic>);
  }

  /// Accepts a help request by setting its status to 'accepted' and recording
  /// the [volunteerId].
  ///
  /// [volunteerId] should come from [AuthService.currentUserId].
  Future<HelpRequest> acceptRequest({
    required String requestId,
    required String volunteerId,
  }) async {
    final response = await _client
        .from('help_requests')
        .update({
          'status': 'accepted',
          'volunteer_id': volunteerId,
        })
        .eq('id', requestId)
        .select()
        .single();

    return HelpRequest.fromMap(response as Map<String, dynamic>);
  }
}
