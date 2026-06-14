import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../services/room_service.dart';
import '../widgets/finished_view.dart';
import '../widgets/game_view.dart';
import '../widgets/lobby_view.dart';
import '../widgets/reveal_view.dart';
import '../widgets/voting_view.dart';

/// Oda ekranı — oda durumuna göre uygun görünümü gösterir.
///
/// Tek bir [StreamBuilder] üzerinden durum değiştiği için ekranlar arası
/// navigasyon yarış koşullarından kaçınılır.
class RoomScreen extends StatefulWidget {
  final String code;
  final String playerId;

  const RoomScreen({super.key, required this.code, required this.playerId});

  @override
  State<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends State<RoomScreen> {
  final _service = RoomService();
  bool _leaving = false;

  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    try {
      await _service.leaveRoom(code: widget.code, playerId: widget.playerId);
    } catch (_) {
      // sessizce yut
    }
  }

  @override
  void dispose() {
    _leave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _leave();
      },
      child: Scaffold(
        body: SafeArea(
          child: StreamBuilder<GameRoom?>(
            stream: _service.roomStream(widget.code),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final room = snapshot.data;
              if (room == null) {
                return _RoomClosed(onBack: () => Navigator.of(context).pop());
              }
              switch (room.status) {
                case RoomStatus.lobby:
                  return LobbyView(
                    room: room,
                    playerId: widget.playerId,
                    service: _service,
                  );
                case RoomStatus.playing:
                  return GameView(
                    room: room,
                    playerId: widget.playerId,
                    service: _service,
                  );
                case RoomStatus.voting:
                  return VotingView(
                    room: room,
                    playerId: widget.playerId,
                    service: _service,
                  );
                case RoomStatus.reveal:
                  return RevealView(
                    room: room,
                    playerId: widget.playerId,
                    service: _service,
                  );
                case RoomStatus.finished:
                  return FinishedView(
                    room: room,
                    playerId: widget.playerId,
                    service: _service,
                  );
                case RoomStatus.unknown:
                  return const Center(child: CircularProgressIndicator());
              }
            },
          ),
        ),
      ),
    );
  }
}

class _RoomClosed extends StatelessWidget {
  final VoidCallback onBack;
  const _RoomClosed({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.meeting_room_outlined, size: 64, color: Colors.white54),
          const SizedBox(height: 16),
          const Text(
            'Oda kapandı',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Oda sahibi ayrıldı ya da oyun sona erdi.',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: onBack, child: const Text('Ana Menü')),
        ],
      ),
    );
  }
}
