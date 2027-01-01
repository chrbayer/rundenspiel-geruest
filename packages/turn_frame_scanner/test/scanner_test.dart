import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:turn_frame_app/turn_frame_app.dart';
import 'package:turn_frame_scanner/turn_frame_scanner.dart';

void main() {
  const channel = MethodChannel('turn_frame/scanner');

  testWidgets('passes on what was read, or says what to do', (tester) async {
    final asked = <Object?>[];
    var allowed = true;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      asked.add(call.arguments);
      if (!allowed) throw PlatformException(code: 'camera');
      return 'text';
    });
    String? read;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          FrameLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: Scaffold(
          body: Builder(
            builder: (context) => ScanButton(
              onPressed: () async => read = await scanText(context),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(ScanButton));
    await tester.pump();
    expect(read, 'text');
    expect(asked, ['Scan QR code']);

    allowed = false;
    await tester.tap(find.byType(ScanButton));
    await tester.pumpAndSettle();
    expect(read, isNull);
    expect(find.textContaining('Without the camera'), findsOneWidget);
  });
}
