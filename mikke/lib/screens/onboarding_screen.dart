import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Future<void> _finish(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(actions: [TextButton(onPressed: () => _finish(context), child: const Text('スキップ'))]),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const Icon(Icons.search, size: 72, color: Color(0xFF00A676)),
              const SizedBox(height: 24),
              Text('探し物を、すぐ見つける。', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              const Text('物の名前、置き場所、写真を端末内に記録します。家の中で「あれどこ？」となる時間を減らします。'),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () => _finish(context), child: const Text('はじめる')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
