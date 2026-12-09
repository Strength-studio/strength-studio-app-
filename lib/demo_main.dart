// Owner Trial Demo APK entrypoint (-t lib/demo_main.dart).
// 100% self-contained offline demo with synthetic Client & Coach accounts.
// Never used by production builds (lib/main.dart remains production-only).
import 'package:material_ui/material_ui.dart';
import 'package:strength_studio/api.dart';
import 'package:strength_studio/demo_backend.dart';
import 'package:strength_studio/design_system.dart';
import 'package:strength_studio/main.dart' show StudioApp;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = StudioApi(
    base: Uri.parse('https://trial-demo.strength-studio.invalid/api/v1/'),
    credentials: DemoCredentials(),
    client: DemoHttpClient(),
  );
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          const ColoredBox(
            color: StudioTokens.ink,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    'OWNER TRIAL DEMO · SAMPLE DATA ONLY (OFFLINE)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: StudioApp(api: api)),
        ],
      ),
    ),
  );
}
