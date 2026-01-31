import 'package:flutter/material.dart';
import './voice.dart';
import './sound.dart';

void main() {
  runApp(const TranscribeApp());
}

class TranscribeApp extends StatelessWidget {
  const TranscribeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D140D), // 极深绿色背景
        primaryColor: const Color(0xFF53D13E), // 亮绿色
      ),
      home: const TranscribePage(),
    );
  }
}

class TranscribePage extends StatefulWidget {
  const TranscribePage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _TranscribePage();
  }
}

class _TranscribePage extends State<TranscribePage> {
  final RealTimeRecorder recorder = RealTimeRecorder();
  final RawPcmPlayer player = RawPcmPlayer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. 顶部 Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Row(
                children: [
                  // 绿点指示器
                  Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Color(0xFF53D13E),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: Color(0xFF53D13E), blurRadius: 8),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    "Real-time Transcribe",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.settings, color: Colors.white, size: 28),
                ],
              ),
            ),

            // 2. 中间文本显示区域
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 30,
                ),
                child: SingleChildScrollView(
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.5,
                        fontWeight: FontWeight.w300,
                        color: Colors.white70,
                      ),
                      children: [
                        const TextSpan(
                          text:
                              "Welcome to the future of voice recognition. Everything you say will be converted into text instantly with high accuracy. ",
                        ),
                        const TextSpan(
                          text:
                              "Observe how the text flows seamlessly as you continue your conversation... ",
                          style: TextStyle(
                            color: Color(0xFF53D13E),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        // 光标
                        WidgetSpan(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Container(
                              width: 3,
                              height: 28,
                              color: const Color(0xFF53D13E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // 3. 底部控制面板
            Container(
              padding: const EdgeInsets.only(top: 40, bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF141D14), // 面板稍浅的颜色
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(40),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 语言切换器
                  Container(
                    width: 260,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F291F),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.translate,
                              size: 18,
                              color: Color(0xFF53D13E),
                            ),
                            SizedBox(width: 8),
                            Text(
                              "English",
                              style: TextStyle(color: Color(0xFF53D13E)),
                            ),
                          ],
                        ),
                        const Icon(Icons.compare_arrows, color: Colors.white54),
                        Text(
                          "Chinese",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // 按钮行 (键盘 - 麦克风 - 清除)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildSmallIconButton(Icons.keyboard, "KEYBOARD"),

                      // 核心麦克风按钮
                      _buildMicButton(),

                      _buildSmallIconButton(Icons.delete_outline, "CLEAR"),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),

      // 4. 底部导航栏
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0D140D),
        selectedItemColor: const Color(0xFF53D13E),
        unselectedItemColor: Colors.white38,
        currentIndex: 1, // 选中 Transcribe
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(
            icon: Icon(Icons.record_voice_over),
            label: 'Transcribe',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // 小图标按钮组件 (键盘和清除)
  Widget _buildSmallIconButton(IconData icon, String label) {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: const Color(0xFF1F291F),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white10),
          ),
          child: Icon(icon, color: Colors.white70),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.white38,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  // 麦克风按钮 (带圆圈层次感)
  Widget _buildMicButton() {
    return TextButton(
      onPressed: () => {recorder.startStreaming()},
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 最外层淡色圆圈
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF53D13E).withAlpha(10),
                width: 1,
              ),
            ),
          ),
          // 次外层淡色圆圈
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF53D13E).withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
          // 主圆圈
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFF53D13E),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0xFF53D13E),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ],
            ),
            child: const Icon(Icons.mic, color: Colors.black, size: 35),
          ),
        ],
      ),
    );
  }
}
