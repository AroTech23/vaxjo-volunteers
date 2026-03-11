import 'package:flutter/material.dart';

import '../models/help_request.dart';
import '../services/help_request_service.dart';
import 'create_help_request_screen.dart';
import 'help_request_detail_screen.dart';

/// Home screen that displays all open help requests fetched from Supabase.
class HelpRequestListScreen extends StatefulWidget {
  const HelpRequestListScreen({super.key});

  @override
  State<HelpRequestListScreen> createState() => _HelpRequestListScreenState();
}

class _HelpRequestListScreenState extends State<HelpRequestListScreen> {
  late Future<List<HelpRequest>> _requestsFuture;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  void _loadRequests() {
    _requestsFuture = HelpRequestService.instance.fetchOpenRequests();
  }

  void _refresh() {
    setState(() {
      _loadRequests();
    });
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Help'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _refresh,
          ),
        ],
      ),
      body: FutureBuilder<List<HelpRequest>>(
        future: _requestsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load help requests.\n'
                      'Make sure your Supabase credentials are set in '
                      'lib/supabase_config.dart.\n\n'
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.volunteer_activism,
                      size: 64,
                      color:
                          Theme.of(context).colorScheme.primary.withAlpha(153)),
                  const SizedBox(height: 16),
                  const Text(
                    'No open help requests yet.',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Be the first to post one!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: requests.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final req = requests[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        _statusColor(req.status).withAlpha(51),
                    child: Icon(
                      Icons.handshake_outlined,
                      color: _statusColor(req.status),
                    ),
                  ),
                  title: Text(
                    req.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${req.category} · ${req.location}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Chip(
                    label: Text(
                      req.status,
                      style: TextStyle(
                        color: _statusColor(req.status),
                        fontSize: 12,
                      ),
                    ),
                    backgroundColor:
                        _statusColor(req.status).withAlpha(26),
                    side: BorderSide(color: _statusColor(req.status)),
                    padding: EdgeInsets.zero,
                  ),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            HelpRequestDetailScreen(request: req),
                      ),
                    );
                    _refresh();
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateHelpRequestScreen(),
            ),
          );
          _refresh();
        },
        icon: const Icon(Icons.add),
        label: const Text('New Request'),
      ),
    );
  }
}
