import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../data/repos.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'dialogs.dart';

/// ตัวเล่นเสียงหนึ่งไฟล์: ปุ่มเล่นหรือหยุด แถบความคืบหน้า และเวลา
/// กดเล่นอันใหม่ อันเดิมจะหยุดเอง
///
/// AudioPlayerBar(filename: alert.audioFilename)
///
/// เหตุที่ไม่มีไฟล์เสียง (audioFilename ว่าง) ให้แสดงข้อความแทน ไม่ต้องใส่ตัวนี้
class AudioPlayerBar extends StatefulWidget {
  AudioPlayerBar({
    required this.filename,
    this.color = AppColors.primary,
    this.iconColor = Colors.white,
    this.trackColor = AppColors.border,
    this.textColor = AppColors.textSecondary,
  }) : super(key: ValueKey(filename)); // ไฟล์เปลี่ยนต้องได้ตัวเล่นใหม่ ไม่งั้นเล่นเสียงของแถวเดิม

  /// ชื่อไฟล์เสียง โหลดตอนกดเล่นครั้งแรกเท่านั้น
  final String filename;

  // สีเปลี่ยนได้ เพราะหน้า C02 พื้นเป็นสีแดง
  final Color color;
  final Color iconColor;
  final Color trackColor;
  final Color textColor;

  @override
  State<AudioPlayerBar> createState() => _AudioPlayerBarState();
}

class _AudioPlayerBarState extends State<AudioPlayerBar> {
  /// ตัวที่เล่นล่าสุดของทั้งแอป (static = ทุกแถบใช้ร่วมกัน) ไว้สั่งหยุดก่อนเล่นอันใหม่
  static AudioPlayer? _lastPlayed;

  AudioPlayer? _player;
  bool _loading = false;

  @override
  void dispose() {
    if (_lastPlayed == _player) _lastPlayed = null;
    _player?.dispose(); // ปิดหน้าแล้วเสียงต้องหยุด
    super.dispose();
  }

  Future<void> _onPressed() async {
    final player = _player ?? await _prepare();
    if (player == null) return;
    if (player.playing) {
      await player.pause();
      return;
    }
    await _lastPlayed?.pause();
    _lastPlayed = player;
    player.play(); // ไม่ใส่ await เพราะคำสั่งนี้จบเมื่อเล่นหมดไฟล์
  }

  /// โหลดไฟล์และเตรียมตัวเล่น คืน null ถ้าไม่สำเร็จหรือปิดหน้าไปก่อน
  Future<AudioPlayer?> _prepare() async {
    setState(() => _loading = true);
    final player = AudioPlayer();
    try {
      final file = await Repos.audio.file(widget.filename);
      await player.setAudioSource(AudioSource.uri(file));
      if (!mounted) {
        await player.dispose();
        return null;
      }
      player.processingStateStream.listen((state) async {
        if (state != ProcessingState.completed) return;
        await player.pause(); // เล่นจบแล้วกลับไปต้นไฟล์ พร้อมกดฟังอีกรอบ
        await player.seek(Duration.zero);
      });
      setState(() => _player = player);
      return player;
    } catch (error) {
      debugPrint('โหลดไฟล์เสียงไม่สำเร็จ: $error');
      await player.dispose();
      if (mounted) showMessage(context, 'เปิดไฟล์เสียงไม่ได้ กรุณาลองใหม่', isError: true);
      return null;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        StreamBuilder<bool>(
          stream: _player?.playingStream,
          builder: (context, snapshot) {
            final playing = snapshot.data ?? false;
            return IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: widget.color,
                foregroundColor: widget.iconColor,
                fixedSize: const Size.square(AppSizes.tapTarget),
              ),
              tooltip: playing ? 'หยุดเสียง' : 'ฟังเสียง',
              onPressed: _loading ? null : _onPressed,
              icon: _loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: widget.color),
                    )
                  : Icon(playing ? Icons.pause : Icons.play_arrow),
            );
          },
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StreamBuilder<Duration>(
            stream: _player?.positionStream,
            builder: (context, snapshot) {
              final position = snapshot.data ?? Duration.zero;
              final total = _player?.duration; // รู้ความยาวหลังโหลดไฟล์แล้วเท่านั้น
              final fraction = total == null || total == Duration.zero
                  ? 0.0
                  : position.inMilliseconds / total.inMilliseconds;
              return Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: fraction.clamp(0, 1).toDouble(),
                      minHeight: 6,
                      color: widget.color,
                      backgroundColor: widget.trackColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    total == null ? '-:--' : '${clockText(position)}/${clockText(total)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: widget.textColor),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
