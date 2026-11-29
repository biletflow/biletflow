import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../l10n/app_localizations.dart';
import '../widgets/status_badge.dart';
import 'support.dart';

class TicketDetailScreen extends StatefulWidget {
  final ApiClient api;
  final String ticketId;
  final Map<String, dynamic> summary;

  const TicketDetailScreen({
    super.key,
    required this.api,
    required this.ticketId,
    required this.summary,
  });

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  Uint8List? _qr;
  String? _qrError;
  bool _qrLoading = true;
  bool _pdfBusy = false;

  @override
  void initState() {
    super.initState();
    _loadQr();
  }

  bool get _canShowQr {
    final status = '${widget.summary['status'] ?? ''}';
    return status == 'VALID' || status == 'CHECKED_IN';
  }

  Future<void> _loadQr() async {
    if (!_canShowQr) {
      setState(() {
        _qrLoading = false;
        _qrError = null;
      });
      return;
    }
    setState(() {
      _qrLoading = true;
      _qrError = null;
      _qr = null;
    });
    try {
      final bytes = await widget.api.getBytes(
        '/api/tickets/${widget.ticketId}/qr.png',
        accept: 'image/png',
      );
      if (mounted) setState(() => _qr = Uint8List.fromList(bytes));
    } on ApiException catch (error) {
      if (mounted) setState(() => _qrError = error.code);
    } catch (_) {
      if (mounted) setState(() => _qrError = 'REQUEST_FAILED');
    } finally {
      if (mounted) setState(() => _qrLoading = false);
    }
  }

  Future<void> _showFullQr() async {
    if (!_canShowQr || _qrLoading) return;
    await _loadQr();
    if (!mounted || _qrError != null || _qr == null) return;
    final bytes = _qr!;
    final l10n = AppLocalizations.of(context);
    final summary = widget.summary;
    final event = summary['event'];
    final title = event is Map ? '${event['title'] ?? ''}' : '';
    final seat = [
      summary['sectionName'],
      summary['rowLabel'],
      summary['seatNumber'],
    ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
    await Navigator.push<void>(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700),
        title: Text(l10n.showAtDoor),
      ),
      body: SafeArea(child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (title.isNotEmpty)
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
          Text('${summary['attendeeName'] ?? ''}', style: const TextStyle(color: Colors.white)),
          Text(l10n.ticketTypeName('${summary['ticketTypeName'] ?? ''}'), style: const TextStyle(color: Colors.white70)),
          if (seat.isNotEmpty) Text(seat, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
          Image.memory(bytes, fit: BoxFit.contain),
        ],
      )),
    )));
  }

  Future<void> _sharePdf() async {
    setState(() => _pdfBusy = true);
    final l10n = AppLocalizations.of(context);
    try {
      final bytes = await widget.api.getBytes(
        '/api/tickets/${widget.ticketId}/pdf',
        accept: 'application/pdf',
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/biletflow-ticket-${widget.ticketId}.pdf');
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'BiletFlow · ${l10n.tickets}',
        sharePositionOrigin: box == null || !box.hasSize
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      );
    } on ApiException catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.apiError(error.code))));
      }
    } catch (_) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.pdfFailed)));
      }
    } finally {
      if (mounted) setState(() => _pdfBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = widget.summary;
    final event = summary['event'];
    final title = event is Map
        ? '${event['title'] ?? l10n.tickets}'
        : l10n.tickets;
    final when = event is Map
        ? formatEventWhen(event['startsAt'], context: context)
        : '';
    final status = '${summary['status'] ?? ''}';
    final seat = [summary['sectionName'], summary['rowLabel'], summary['seatNumber']].whereType<String>().where((part) => part.isNotEmpty).join(' ');

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(l10n.ticketTypeName('${summary['ticketTypeName'] ?? ''}')),
          Text('${summary['attendeeName'] ?? ''}'),
          if (seat.isNotEmpty) Text(seat),
          if (when.isNotEmpty) Text(when),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusBadge.ticket(status, l10n.ticketStatus(status)),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.admissionQr,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (!_canShowQr)
            Text(
              status == 'REFUNDED' || status == 'CANCELLED'
                  ? l10n.ticketInvalid
                  : l10n.qrUnavailable,
            )
          else if (_qrLoading)
            const Center(child: CircularProgressIndicator())
          else if (_qrError != null) ...[
            Text(
              l10n.apiError(_qrError!),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            TextButton(onPressed: _loadQr, child: Text(l10n.refresh)),
          ] else if (_qr != null)
            Center(
              child: InkWell(onTap: _showFullQr, child: Image.memory(
                _qr!,
                width: 240,
                height: 240,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              )),
            ),
          if (_canShowQr && _qr != null && !_qrLoading && _qrError == null)
            OutlinedButton.icon(
              onPressed: _showFullQr,
              icon: const Icon(Icons.fullscreen),
              label: Text(l10n.showAtDoor),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _pdfBusy ? null : _sharePdf,
            icon: const Icon(Icons.picture_as_pdf),
            label: Text(_pdfBusy ? l10n.preparingPdf : l10n.sharePdf),
          ),
          if (_qr != null) ...[
            const SizedBox(height: 8),
            Text(l10n.qrNote, style: Theme.of(context).textTheme.bodySmall),
          ],
          TextButton.icon(
            icon: const Icon(Icons.support_agent),
            label: Text(l10n.support),
            onPressed: () async {
              final caseId = await Navigator.push<String>(
                context,
                MaterialPageRoute(
                  builder: (_) => SupportComposer(
                    api: widget.api,
                    ticketId: widget.ticketId,
                  ),
                ),
              );
              if (!context.mounted || caseId == null) return;
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SupportThread(api: widget.api, id: caseId),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
