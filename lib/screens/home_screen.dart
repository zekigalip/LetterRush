import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/avatars.dart';
import '../models/game_models.dart';
import '../services/deep_link_service.dart';
import '../services/room_service.dart';
import '../theme/app_theme.dart';
import 'room_screen.dart';

/// Giriş ekranı: isim gir, oda kur veya koda göre katıl.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = RoomService();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  bool _busy = false;
  int _avatarIndex = 0;
  int _colorIndex = 0;

  @override
  void initState() {
    super.initState();
    // Deep link ile gelen oda kodunu koda yaz.
    _applyPendingCode();
    DeepLinkService.pendingCode.addListener(_applyPendingCode);
  }

  void _applyPendingCode() {
    final code = DeepLinkService.pendingCode.value;
    if (code != null && code.isNotEmpty) {
      _codeController.text = code;
      DeepLinkService.pendingCode.value = null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Oda kodu hazır: $code — isim girip katıl!')),
        );
      }
    }
  }

  @override
  void dispose() {
    DeepLinkService.pendingCode.removeListener(_applyPendingCode);
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String get _name => _nameController.text.trim();

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _createRoom() async {
    if (_name.isEmpty) {
      _snack('Önce bir isim gir.');
      return;
    }
    setState(() => _busy = true);
    try {
      final result = await _service.createRoom(
        hostName: _name,
        avatarIndex: _avatarIndex,
        colorIndex: _colorIndex,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RoomScreen(
            code: result.code,
            playerId: result.playerId,
          ),
        ),
      );
    } catch (e) {
      _snack('Oda kurulamadı: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _joinRoom() async {
    if (_name.isEmpty) {
      _snack('Önce bir isim gir.');
      return;
    }
    final code = _codeController.text.trim().toUpperCase();
    if (code.length < 4) {
      _snack('Geçerli bir oda kodu gir.');
      return;
    }
    setState(() => _busy = true);
    try {
      final playerId = await _service.joinRoom(
        code: code,
        name: _name,
        avatarIndex: _avatarIndex,
        colorIndex: _colorIndex,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RoomScreen(code: code, playerId: playerId),
        ),
      );
    } on RoomException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack('Katılma hatası: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                const _Logo(),
                const SizedBox(height: 24),
                const _CategoryStrip(),
                const SizedBox(height: 32),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 16,
                  decoration: const InputDecoration(
                    labelText: 'Adın',
                    prefixIcon: Icon(Icons.person_outline),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 18),
                _AvatarPicker(
                  avatarIndex: _avatarIndex,
                  colorIndex: _colorIndex,
                  onAvatar: (i) => setState(() => _avatarIndex = i),
                  onColor: (i) => setState(() => _colorIndex = i),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _busy ? null : _createRoom,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Yeni Oda Kur'),
                ),
                const SizedBox(height: 28),
                Row(
                  children: const [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('veya'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 4,
                  inputFormatters: [
                    UpperCaseTextFormatter(),
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
                  ],
                  style: const TextStyle(
                    fontSize: 24,
                    letterSpacing: 8,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    labelText: 'Oda Kodu',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _joinRoom,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: AppTheme.tertiary, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.login),
                  label: const Text('Odaya Katıl'),
                ),
                const SizedBox(height: 24),
                if (_busy)
                  const Center(child: CircularProgressIndicator())
                else
                  const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.45),
                blurRadius: 32,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Image.asset(
              'assets/icon/icon.png',
              width: 104,
              height: 104,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Hayvan Bitki Şehir',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          'Arkadaşlarınla online yarış!',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
        ),
      ],
    );
  }
}

/// Avatar emojisi ve renk seçici.
class _AvatarPicker extends StatelessWidget {
  final int avatarIndex;
  final int colorIndex;
  final ValueChanged<int> onAvatar;
  final ValueChanged<int> onColor;

  const _AvatarPicker({
    required this.avatarIndex,
    required this.colorIndex,
    required this.onAvatar,
    required this.onColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = Avatars.colorAt(colorIndex);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.face_retouching_natural, size: 18, color: Colors.white70),
              const SizedBox(width: 6),
              const Text('Avatarın', style: TextStyle(fontWeight: FontWeight.w600)),
              const Spacer(),
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 2),
                ),
                child: Text(Avatars.emojiAt(avatarIndex),
                    style: const TextStyle(fontSize: 20)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < Avatars.emojis.length; i++)
                GestureDetector(
                  onTap: () => onAvatar(i),
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == avatarIndex
                          ? color.withValues(alpha: 0.3)
                          : AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(10),
                      border: i == avatarIndex
                          ? Border.all(color: color, width: 2)
                          : null,
                    ),
                    child: Text(Avatars.emojis[i],
                        style: const TextStyle(fontSize: 18)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < Avatars.colors.length; i++)
                GestureDetector(
                  onTap: () => onColor(i),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Avatars.colors[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == colorIndex ? Colors.white : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 6 kategoriyi renkli rozetlerle gösteren şerit.
class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in Category.values)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppTheme.categoryColor(c.key).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.categoryColor(c.key).withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(c.emoji, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 5),
                Text(
                  c.label,
                  style: TextStyle(
                    color: AppTheme.categoryColor(c.key),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Girilen metni büyük harfe çeviren formatter.
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
