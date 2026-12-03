import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Pengendali proteksi layar (Android FLAG_SECURE).
///
/// Dipakai hanya pada layar yang menampilkan data sensitif: Pusat Keamanan
/// dan Pengaturan AI. Layar biasa tidak diproteksi agar dokumentasi dan
/// aksesibilitas (misalnya pembaca layar) tidak terganggu.
class SecureScreen {
  const SecureScreen._();

  static const _channel = MethodChannel(
    'com.example.week15_secure/secure_screen',
  );

  /// Menyalakan proteksi. Tidak melakukan apa pun di luar Android.
  static Future<void> enable() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<bool>('enable');
    } on MissingPluginException {
      // Platform tanpa implementasi (mis. test) diabaikan.
    }
  }

  /// Mematikan proteksi agar layar berikutnya bisa ditangkap normal.
  static Future<void> disable() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<bool>('disable');
    } on MissingPluginException {
      // Platform tanpa implementasi (mis. test) diabaikan.
    }
  }
}

/// Membungkus halaman sensitif dan menyalakan FLAG_SECURE selama halaman hidup.
class SecureScreenScope extends StatefulWidget {
  const SecureScreenScope({super.key, required this.child});

  final Widget child;

  @override
  State<SecureScreenScope> createState() => _SecureScreenScopeState();
}

class _SecureScreenScopeState extends State<SecureScreenScope> {
  @override
  void initState() {
    super.initState();
    SecureScreen.enable();
  }

  @override
  void dispose() {
    SecureScreen.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
