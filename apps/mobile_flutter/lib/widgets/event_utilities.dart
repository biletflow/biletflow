import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/api.dart';
import '../l10n/app_localizations.dart';

class EventUtilities extends StatefulWidget {
  const EventUtilities({super.key, required this.api, required this.calendarPath, this.venue});
  final ApiClient api;
  final String calendarPath;
  final Object? venue;

  @override
  State<EventUtilities> createState() => _EventUtilitiesState();
}

class _EventUtilitiesState extends State<EventUtilities> {
  bool busy = false;

  String label(String en, String ru, String kk) =>
      switch (AppLocalizations.of(context).locale.languageCode) {
        'ru' => ru,
        'kk' => kk,
        _ => en,
      };

  Rect? get shareOrigin {
    final box = context.findRenderObject() as RenderBox?;
    return box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  }

  Future<void> calendar() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final bytes = await widget.api.getBytes(widget.calendarPath, accept: 'text/calendar');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/biletflow-event.ics');
      await file.writeAsBytes(bytes, flush: true);
      if (!mounted) return;
      await Share.shareXFiles([XFile(file.path, mimeType: 'text/calendar')], sharePositionOrigin: shareOrigin);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(label('Could not export calendar', 'Не удалось экспортировать календарь', 'Күнтізбені экспорттау мүмкін болмады'))));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final venue = widget.venue;
    final location = venue is Map
        ? [venue['name'], venue['address'], venue['city'], venue['country']].whereType<String>().where((value) => value.isNotEmpty).join(', ')
        : '';
    final url = Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': location});
    return Wrap(spacing: 8, runSpacing: 8, children: [
      OutlinedButton.icon(onPressed: busy ? null : calendar, icon: const Icon(Icons.calendar_month), label: Text(label('Add to calendar', 'В календарь', 'Күнтізбеге'))),
      if (location.isNotEmpty)
        OutlinedButton.icon(
          onPressed: () async {
            try {
              if (await launchUrl(url, mode: LaunchMode.externalApplication)) {
                return;
              }
            } catch (_) {
              // Use the share sheet if no external activity can open the URL.
            }
            if (!context.mounted) return;
            try {
              await Share.share(url.toString(), sharePositionOrigin: shareOrigin);
            } catch (_) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(label('Could not open maps', 'Не удалось открыть карту', 'Картаны ашу мүмкін болмады')),
              ));
            }
          },
          icon: const Icon(Icons.map_outlined),
          label: Text(label('Open in Maps', 'Открыть на карте', 'Картадан ашу')),
        ),
    ]);
  }
}
