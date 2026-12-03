import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/app_config.dart';
import '../../../../core/secure_log.dart';
import '../../../auth/data/token_store.dart';

/// Halaman bukti hardening Week 15.
///
/// Halaman ini tidak menampilkan nilai rahasia. Yang ditampilkan hanya
/// status ada/tidaknya nilai, hasil penyamaran log, dan inventaris
/// konfigurasi. Tujuannya agar bukti bisa diambil lewat screenshot tanpa
/// ikut membocorkan token.
class SecurityCenterPage extends ConsumerStatefulWidget {
  const SecurityCenterPage({super.key});

  @override
  ConsumerState<SecurityCenterPage> createState() => _SecurityCenterPageState();
}

class _SecurityCenterPageState extends ConsumerState<SecurityCenterPage> {
  // Nilai contoh sengaja sintetis (semua nol) agar screenshot tidak memuat
  // data pribadi nyata, sesuai aturan modul: bukti harus tersamarkan.
  final _redactionController = TextEditingController(
    text:
        'NIK 0000000000000000, HP 080000000000, email demo@example.com, '
        'token Bearer eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJkZW1vIn0.demo000signature',
  );

  static const _tokenStore = SecureTokenStore();
  static const _storage = FlutterSecureStorage();

  bool? _hasAccessToken;
  bool? _hasRefreshToken;
  bool? _hasAiKey;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  @override
  void dispose() {
    _redactionController.dispose();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    final access = await _tokenStore.readAccess();
    final refresh = await _tokenStore.readRefresh();
    final aiKey = await _storage.read(key: 'ai_api_key');
    if (!mounted) return;
    setState(() {
      _hasAccessToken = access != null && access.isNotEmpty;
      _hasRefreshToken = refresh != null && refresh.isNotEmpty;
      _hasAiKey = aiKey != null && aiKey.isNotEmpty;
    });
  }

  Future<void> _writeProbeToken() async {
    setState(() => _busy = true);
    await _tokenStore.save(
      'probe-access-token-week15',
      'probe-refresh-token-week15',
    );
    SecureLog.debug('Token uji disimpan untuk demonstrasi run-as');
    await _refreshStatus();
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Token uji disimpan di secure storage. Jalankan run-as untuk membuktikan '
          'nilai ini tidak muncul di shared_prefs.',
        ),
      ),
    );
  }

  Future<void> _clearTokens() async {
    setState(() => _busy = true);
    await _tokenStore.clear();
    await _refreshStatus();
    if (!mounted) return;
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final redacted = SecureLog.redact(_redactionController.text);

    return Scaffold(
      appBar: AppBar(title: const Text('Pusat Keamanan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: 'Status Penyimpanan',
            subtitle:
                'Nilai rahasia hanya ditampilkan sebagai status ada/tidak. '
                'Isi token tidak pernah dirender di layar.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusRow(label: 'Access token', present: _hasAccessToken),
                _StatusRow(label: 'Refresh token', present: _hasRefreshToken),
                _StatusRow(label: 'API key Gemini', present: _hasAiKey),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: _busy ? null : _writeProbeToken,
                      child: const Text('Simpan token uji'),
                    ),
                    OutlinedButton(
                      onPressed: _busy ? null : _clearTokens,
                      child: const Text('Hapus token'),
                    ),
                    TextButton(
                      onPressed: _busy ? null : _refreshStatus,
                      child: const Text('Muat ulang status'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Penyamaran Log',
            subtitle:
                'Semua log melewati SecureLog.redact sebelum dicetak. '
                'Ubah teks di bawah untuk melihat hasil penyamaran.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _redactionController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Teks mentah',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    redacted,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Inventaris Konfigurasi',
            subtitle:
                'Nilai konfigurasi build. Tidak ada rahasia di sini karena '
                '--dart-define dapat diekstrak dari binary.',
            child: Column(
              children: AppConfig.inventory.entries
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 120,
                            child: Text(
                              e.key,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(child: Text(e.value)),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          const _SectionCard(
            title: 'Kontrol yang Sudah Aktif',
            subtitle: 'Dipetakan ke OWASP Mobile Top 10 (2024).',
            child: Column(
              children: [
                _ControlRow(
                  code: 'M1',
                  text: 'Token dan API key di secure storage',
                ),
                _ControlRow(
                  code: 'M5',
                  text: 'Cleartext ditolak, network config eksplisit',
                ),
                _ControlRow(
                  code: 'M8',
                  text: 'allowBackup=false, FLAG_SECURE di layar sensitif',
                ),
                _ControlRow(
                  code: 'M9',
                  text: 'Tidak ada token di SharedPreferences',
                ),
                _ControlRow(
                  code: 'M10',
                  text: 'Kriptografi diserahkan ke Keystore/Keychain',
                ),
                _ControlRow(
                  code: 'M6',
                  text: 'Log disamarkan dan nonaktif di release',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.present});

  final String label;
  final bool? present;

  @override
  Widget build(BuildContext context) {
    final text = switch (present) {
      null => 'memeriksa...',
      true => 'tersimpan',
      false => 'belum ada',
    };
    final icon = switch (present) {
      null => Icons.hourglass_empty,
      true => Icons.check_circle,
      false => Icons.remove_circle_outline,
    };
    final color = switch (present) {
      null => Theme.of(context).colorScheme.outline,
      true => Colors.green,
      false => Theme.of(context).colorScheme.outline,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(text, style: TextStyle(color: color)),
        ],
      ),
    );
  }
}

class _ControlRow extends StatelessWidget {
  const _ControlRow({required this.code, required this.text});

  final String code;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              code,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
