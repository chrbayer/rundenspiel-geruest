import 'package:material_ui/material_ui.dart';
import 'package:turn_frame/client.dart';

import '../l10n/frame_localizations.dart';
import 'frame.dart';

/// Who runs a server and what it does with data, as told by the server.
class LegalScreen extends StatefulWidget {
  const LegalScreen(this.server, {super.key});
  final Uri server;

  static Future<void> open(BuildContext context, Uri server) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => LegalScreen(server)),
  );

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

class _LegalScreenState extends State<LegalScreen> {
  List<LegalPage>? _pages;
  String? _error;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    final l = FrameLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final frame = Frame.of(context), api = frame.openApi(widget.server);
    List<LegalPage>? pages;
    String? error;
    try {
      pages = await api.legal(language);
    } on ServerException catch (e) {
      // Older servers do not know the question.
      error = e.reason == ServerException.badRequest
          ? l.legalNone
          : frame.refusal(e.reason);
    } on Unreachable {
      error = l.unreachable;
    } finally {
      api.close();
    }
    if (!mounted) return;
    setState(() {
      _pages = pages;
      _error = pages != null && pages.isEmpty ? l.legalNone : error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = FrameLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final error = _error;
    return Scaffold(
      appBar: AppBar(title: Text(l.legal)),
      body: SafeArea(
        child: _pages == null && error == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    // Addresses are there to be copied.
                    child: SelectionArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l.legalServer(widget.server.authority),
                            style: text.bodySmall,
                          ),
                          if (error != null) ...[
                            const SizedBox(height: 16),
                            Text(error),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() => _error = _pages = null);
                                  _load();
                                },
                                child: Text(l.retry),
                              ),
                            ),
                          ],
                          for (final page in _pages ?? <LegalPage>[]) ...[
                            const SizedBox(height: 24),
                            Text(page.title, style: text.headlineSmall),
                            for (final s in page.sections) ...[
                              const SizedBox(height: 12),
                              Text(s.title, style: text.titleMedium),
                              const SizedBox(height: 4),
                              Text(s.text),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
