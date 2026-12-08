import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    unawaited(
      FirebaseAnalytics.instance.logEvent(
        name: 'home_screen_viewed',
        parameters: const {'screen_name': 'home'},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Campus Notify - Home')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Home Page Placeholder'),
            if (kDebugMode || const bool.fromEnvironment('TELEMETRY_TEST')) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  await FirebaseCrashlytics.instance.recordError(
                    StateError('Manual non-fatal Crashlytics verification'),
                    StackTrace.current,
                    reason: 'Test-build telemetry verification',
                    fatal: false,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Non-fatal test error recorded'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.bug_report_outlined),
                label: const Text('Send non-fatal test error'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
