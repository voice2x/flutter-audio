import 'dart:async';
import 'dart:typed_data';
// import 'package:flutter_sound/public/flutter_sound.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import './sound.dart';

class RealTimeRecorder {
  final AudioRecorder _audioRecorder = AudioRecorder();
  final RawPcmPlayer player = RawPcmPlayer();
  StreamSubscription<Uint8List>? _onDataReceived;

  Future<void> startStreaming() async {
    // 1. 检查并申请权限
    var status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      print("未获得录音权限");
      return;
    }

    // 2. 配置录音参数 (PCM 16-bit 常用格式)
    final config = RecordConfig(
      encoder: AudioEncoder.pcm16bits, // 获取原始 PCM 数据
      sampleRate: 16000, // 采样率，语音识别常用 16k
      numChannels: 1, // 单声道
      streamBufferSize: 96000,
      androidConfig: AndroidRecordConfig(
        audioSource: AndroidAudioSource.voiceCommunication,
      ),
    );

    // 3. 开启流式录制
    final stream = await _audioRecorder.startStream(config);

    await player.initAudioSession();

    await player.init();

    await player.start();

    // 4. 监听实时数据
    _onDataReceived = stream.listen((Uint8List data) {
      // 在这里处理实时音频字节流 (data)
      // 例如：发送到服务器、更新波形图等
      // print("接收到音频数据包: ${data.length}");
      player.playBuffer(data);
    });
  }

  Future<void> stop() async {
    await _onDataReceived?.cancel();
    await _audioRecorder.stop();
    await _audioRecorder.dispose();
  }
}
