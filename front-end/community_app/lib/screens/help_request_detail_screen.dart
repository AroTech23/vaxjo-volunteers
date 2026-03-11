import 'package:flutter/material.dart';

import '../models/help_request.dart';
import '../services/auth_service.dart';
import '../services/help_request_service.dart';

/// Screen showing the full details of a single help request.
///
/// The "Offer to Help" button calls [HelpRequestService.acceptRequest] with
/// the current user's ID from [AuthService].
///
/// TODO: once Supabase Auth is integrated, [AuthService.currentUserId] will
///       return the real signed-in user's UUID automatically.
class HelpRequestDetailScreen extends StatefulWidget {
  final HelpRequest request;

  const HelpRequestDetailScreen({super.key, required this.request});

  @override
  State<HelpRequestDetailScreen> createState() =>
      _HelpRequestDetailScreenState();
}

class _HelpRequestDetailScreenState extends State<HelpRequestDetailScreen> {
  late HelpRequest _request;
  bool _isAccepting = false;

  @override
  void initState() {
    super.initState();
    _request = widget.request;
  }

  Future<void> _offerToHelp() async {
    setState(() => _isAccepting = true);

    try {
      final updated = await HelpRequestService.instance.acceptRequest(
        requestId: _request.id,
        // TODO: replace with real Supabase Auth user ID once sign-in is added.
        volunteerId: AuthService.instance.currentUserId,
      );

      if (!mounted) return;
      setState(() => _request = updated);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have offered to help! 🎉')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isAccepting = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.orange;
      case 'completed':
        return Colors.grey;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isOpen = _request.status == 'open';

    return Scaffold(
      appBar: AppBar(title: const Text('Help Request')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Title ──────────────────────────────────────────────────────
            Text(_request.title, style: textTheme.headlineSmall),
            const SizedBox(height: 8),

            // ── Status chip ────────────────────────────────────────────────
            Chip(
              avatar: Icon(
                Icons.circle,
                size: 12,
                color: _statusColor(_request.status),
              ),
              label: Text(
                _request.status.toUpperCase(),
                style: TextStyle(
                  color: _statusColor(_request.status),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              backgroundColor:
                  _statusColor(_request.status).withAlpha(26),
              side: BorderSide(color: _statusColor(_request.status)),
            ),
            const SizedBox(height: 20),

            // ── Meta row (category + location) ─────────────────────────────
            _MetaRow(
              icon: Icons.category_outlined,
              label: 'Category',
              value: _request.category,
            ),
            const SizedBox(height: 8),
            _MetaRow(
              icon: Icons.location_on_outlined,
              label: 'Location',
              value: _request.location.isEmpty ? '—' : _request.location,
            ),
            const SizedBox(height: 8),
            _MetaRow(
              icon: Icons.access_time_outlined,
              label: 'Posted',
              value: _formatDate(_request.createdAt),
            ),
            const Divider(height: 32),

            // ── Description ────────────────────────────────────────────────
            Text('Description', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(_request.description, style: textTheme.bodyLarge),
            const SizedBox(height: 32),

            // ── Offer to help button ───────────────────────────────────────
            if (isOpen)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isAccepting ? null : _offerToHelp,
                  icon: _isAccepting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.volunteer_activism),
                  label: Text(
                      _isAccepting ? 'Accepting…' : 'Offer to Help'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              )
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: Colors.grey),
                    const SizedBox(width: 12),
                    Text(
                      _request.status == 'accepted'
                          ? 'A volunteer has already accepted this request.'
                          : 'This request has been completed.',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}';
  }
}

/// A small label-value row used in the detail screen.
class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey),
        const SizedBox(width: 8),
        Text('$label: ',
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: Colors.grey)),
        Expanded(child: Text(value)),
      ],
    );
  }
}
