import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../l10n/app_localizations.dart';
import '../widgets/empty_state.dart';
import 'order_status.dart';
import 'support.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.api});
  final ApiClient api;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Map<String, dynamic>>> notifications = load();

  Future<List<Map<String, dynamic>>> load() async {
    final data = await widget.api.get('/api/notifications');
    return (data['notifications'] as List? ?? const [])
        .whereType<Map>()
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }

  void refresh() => setState(() => notifications = load());

  Future<void> open(Map<String, dynamic> row) async {
    final id = '${row['id'] ?? ''}';
    if (row['readAt'] == null && id.isNotEmpty) {
      try {
        await widget.api.post('/api/notifications/${Uri.encodeComponent(id)}/read', {});
      } on ApiException catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).apiError(error.code))),
        );
        return;
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).apiError('REQUEST_FAILED'))),
        );
        return;
      }
    }
    if (!mounted) return;
    final payload = row['payload'];
    final data = payload is Map ? Map<String, dynamic>.from(payload) : const <String, dynamic>{};
    final caseId = data['caseId'];
    final orderId = data['orderId'];
    if (caseId is String && caseId.isNotEmpty) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SupportThread(api: widget.api, id: caseId)),
      );
    } else if (orderId is String && orderId.isNotEmpty) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OrderStatusScreen(api: widget.api, orderId: orderId)),
      );
    }
    if (mounted) refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: notifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState();
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            return ErrorState(
              message: l10n.apiError(error is ApiException ? error.code : ''),
              onRetry: refresh,
              retryLabel: l10n.refresh,
            );
          }
          final rows = snapshot.data ?? const <Map<String, dynamic>>[];
          if (rows.isEmpty) {
            return EmptyState(icon: Icons.notifications_none, title: l10n.noNotifications);
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final row = rows[index];
              final read = row['readAt'] != null;
              final created = DateTime.tryParse('${row['createdAt']}');
              final when = created == null
                  ? ''
                  : '${MaterialLocalizations.of(context).formatMediumDate(created.toLocal())} '
                      '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(created.toLocal()))}';
              return Card(
                child: ListTile(
                  leading: Icon(read ? Icons.notifications_none : Icons.notifications_active),
                  title: Text(
                    '${row['subject'] ?? ''}',
                    style: read ? null : const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(['${row['body'] ?? ''}', if (when.isNotEmpty) when].join('\n')),
                  isThreeLine: true,
                  onTap: () => open(row),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
