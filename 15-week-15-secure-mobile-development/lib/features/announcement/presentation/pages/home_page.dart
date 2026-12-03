import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../routes.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Notify'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            tooltip: 'Pusat Keamanan',
            onPressed: () => context.go(AppRoutes.securityCenter),
          ),
          IconButton(
            icon: const Icon(Icons.feedback_outlined),
            tooltip: 'Umpan Balik Beta',
            onPressed: () => context.go(AppRoutes.betaFeedback),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) context.go(AppRoutes.login);
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school, size: 64, color: Colors.blue),
            const SizedBox(height: 16),
            const Text(
              'Selamat Datang!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Secure Mobile Development - Week 15'),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.notifications),
              label: const Text('Lihat Pengumuman'),
              onPressed: () => context.go(AppRoutes.announcements),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              icon: const Icon(Icons.note),
              label: const Text('Catatan Pribadi'),
              onPressed: () => context.go(AppRoutes.notes),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.smart_toy),
              label: const Text('Tanya AI'),
              onPressed: () => context.go(AppRoutes.ai),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              icon: const Icon(Icons.security),
              label: const Text('Pusat Keamanan'),
              onPressed: () => context.go(AppRoutes.securityCenter),
            ),
          ],
        ),
      ),
    );
  }
}
