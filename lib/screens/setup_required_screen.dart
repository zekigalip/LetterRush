import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Firebase yapılandırılmadığında gösterilen kurulum yönergesi ekranı.
class SetupRequiredScreen extends StatelessWidget {
  const SetupRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      '1.  npm i -g firebase-tools  →  firebase login',
      '2.  dart pub global activate flutterfire_cli',
      '3.  Proje kökünde:  flutterfire configure',
      '4.  Firestore Database\'i oluştur (test modunda başlayabilir)',
      '5.  Uygulamayı yeniden başlat',
    ];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Row(
                children: const [
                  Text('🐾🌿🏙️', style: TextStyle(fontSize: 32)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Firebase Kurulumu Gerekli',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Online oyun için Firebase Firestore bağlantısı gerekiyor. '
                'Aşağıdaki adımları bir kez uygula:',
                style: TextStyle(fontSize: 15, height: 1.4),
              ),
              const SizedBox(height: 24),
              ...steps.map(
                (s) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    s,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13.5,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'İpucu: flutterfire configure komutu lib/firebase_options.dart '
                  'dosyasını gerçek anahtarlarla otomatik günceller.',
                  style: TextStyle(fontSize: 13.5, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
