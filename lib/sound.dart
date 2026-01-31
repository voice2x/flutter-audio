import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:audio_session/audio_session.dart';

class RawPcmPlayer {
  FlutterSoundPlayer? _player;
  bool _isPlayerOpened = false;

  RawPcmPlayer() {
    _player = FlutterSoundPlayer();
  }

  Future<void> initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(
      AudioSessionConfiguration(
        // iOS 配置：使用 playAndRecord 分类和 voiceChat 模式
        avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
        avAudioSessionCategoryOptions:
            AVAudioSessionCategoryOptions.allowBluetooth |
            AVAudioSessionCategoryOptions.defaultToSpeaker,
        avAudioSessionMode: AVAudioSessionMode.voiceChat,

        // Android 配置：关键点在这里
        androidAudioAttributes: const AndroidAudioAttributes(
          contentType: AndroidAudioContentType.speech, // 语音类型
          usage: AndroidAudioUsage.voiceCommunication, // 通讯用途，触发系统级 AEC
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,

        // androidAudioMode: AndroidAudioMode.communication, // 强制进入通讯模式
      ),
    );
    // await session.setAndroidAudioMode(AndroidAudioMode.communication);

    // 激活会话
    await session.setActive(true);
  }

  // 1. 初始化播放器
  Future<void> init() async {
    await _player!.openPlayer();
    _isPlayerOpened = true;

    // 设置播放完成后的回调（流模式下通常手动控制停止）
    await _player!.setSubscriptionDuration(const Duration(milliseconds: 100));
  }

  // 2. 开启流式播放模式
  Future<void> start() async {
    if (!_isPlayerOpened) return;

    await _player!.startPlayerFromStream(
      codec: Codec.pcm16, // 原始 PCM 格式
      numChannels: 1, // 单声道（需与录音一致）
      sampleRate: 16000,
      interleaved: false,
      bufferSize: 96000,
    );
  }

  // 3. 实时喂入音频数据 (Uint8List)
  // 这个方法应该在录音机的监听回调中被调用
  void playBuffer(Uint8List data) {
    print("dsfdsgdgdf ${data.length} ${_player!.isPlaying}");
    if (_player != null && _player!.isPlaying) {
      print("dsfdsgdgdf ${data.length}");
      // 9.30.0 版本中，使用 foodSink 将字节放入播放缓冲区
      _player!.startPlayerFromMic();
    }
  }

  // 4. 停止并关闭
  Future<void> stop() async {
    if (_player != null) {
      await _player!.stopPlayer();
      await _player!.closePlayer();
      _player = null;
    }
  }
}
