import 'package:chigusa_app63_new/screens/shift/shift_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification/notification_screen.dart';
import '../widgets/main_drawer.dart';
import '../bottom_navigation.dart';
import '../providers/login_data_provider.dart';
import '../notification_manager.dart';
import 'notification/send_notification_screen.dart';
import 'home/map_screen.dart';
import 'taiikusai/result_screen.dart';
import 'home/theme_song/theme_song_screen.dart';
import 'taiikusai/update_result_screen.dart';
import 'quiz/quiz_screen.dart';
import 'package:dots_indicator/dots_indicator.dart';

// 62ndver のインポート
import 'package:chigusa_app63_new/screens/iroiro/tenzikitei/gakusinn/gakusin.dart';
import 'package:chigusa_app63_new/screens/iroiro/kitei/kitei.dart';
import 'package:chigusa_app63_new/screens/iroiro/tenzikitei/tennzikittei.dart';
import 'package:chigusa_app63_new/screens/iroiro/tukaikata.dart';
import 'package:chigusa_app63_new/screens/iroiro/zaregoto.dart';
import 'iroiro/aisatu.dart';
import 'iroiro/yaku.dart';

const List<String> _slideImages = [
  'assets/images/home/homeimage.jpg',
  'assets/images/home/taiikusai.jpg',
  'assets/images/home/zenkou.jpg',
];

class HomeScreen extends ConsumerStatefulWidget {
  static const routeName = "/home-screen";
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _pageController = PageController();
  double _dotsIndex = 0;

  @override
  void initState() {
    super.initState();
    _init();
    _pageController.addListener(() {
      setState(() {
        _dotsIndex = _pageController.page ?? 0;
      });
    });
  }

  Future<void> _init() async {
    LoginDataManager.setLoginDataProviderDataFromLocal(ref);
    NotificationManager.initializeLocNotification();
    NotificationManager.requestPermissions();
    FirebaseMessaging.onBackgroundMessage(NotificationManager.firebaseMessagingBackgroundHandler);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _eventButton({required String label, required void Function() onPressed}) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        maximumSize: const Size(200, 150),
        backgroundColor: const Color.fromARGB(255, 0, 255, 174),
        side: const BorderSide(color: Color.fromARGB(255, 255, 255, 255)),
        fixedSize: const Size(100, 100),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _functionButton({required String text, required IconData icon, required void Function() onPressed}) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.transparent,
        side: const BorderSide(color: Colors.transparent),
        // ★修正1: 横3列配置を維持し、高さを110に増やしてテキストのオーバーフローを防ぐ
        fixedSize: const Size(100, 110),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color.fromARGB(255, 0, 255, 174)),
          // アイコンとテキストの間隔を空ける
          const SizedBox(height: 4), 
          Text(
            text,
            style: const TextStyle(color: Color.fromARGB(255, 91, 91, 91)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("第63回千種祭"),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).pushNamed(NotificationScreen.routeName),
            icon: const Icon(Icons.notifications),
          ),
        ],
      ),
      drawer: const MainDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ===== スライドショー =====
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slideImages.length,
                itemBuilder: (ctx, index) {
                  return Image.asset(
                    _slideImages[index],
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5.0),
              child: DotsIndicator(
                dotsCount: _slideImages.length,
                position: _dotsIndex,
                decorator: DotsDecorator(
                  activeColor: const Color.fromARGB(255, 0, 255, 174),
                  size: const Size.square(9.0),
                  activeSize: const Size(18.0, 9.0),
                  activeShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
                ),
              ),
            ),
            // ===== イベント =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: Column(
                children: [
                  const SizedBox(
                    width: double.infinity,
                    child: Text('イベント', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _eventButton(label: "体育祭", onPressed: () => ref.read(bottomNavigationProvider.notifier).set(1)),
                      _eventButton(label: "文化祭", onPressed: () => ref.read(bottomNavigationProvider.notifier).set(2)),
                      _eventButton(label: "全校企画", onPressed: () => ref.read(bottomNavigationProvider.notifier).set(3)),
                    ],
                  ),
                  const SizedBox(height: 30),

                  // ===== 機能 =====
                  const SizedBox(
                    width: double.infinity,
                    child: Text('機能', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    // ★修正2: Wrapの間隔調整 (横3列を確定させ、縦のオーバーフローを防ぐ)
                    spacing: 5.0, 
                    runSpacing: 10.0,
                    alignment: WrapAlignment.spaceAround,
                    children: [
                      _functionButton(text: "マップ", icon: Icons.map, onPressed: () => Navigator.of(context).pushNamed(MapScreen.routeName)),
                      _functionButton(text: "テーマソング", icon: Icons.music_note, onPressed: () => Navigator.of(context).pushNamed(ThemeSongScreen.routeName)),
                      _functionButton(text: "体育祭結果", icon: Icons.scoreboard, onPressed: () => Navigator.of(context).pushNamed(ResultScreen.routeName)),
                      _functionButton(text: "cgs\nクイズ", icon: Icons.lightbulb_outline, onPressed: () => Navigator.of(context).pushNamed(QuizPage.routeName)),
                      _functionButton(text: '戯言', icon: Icons.record_voice_over, onPressed: () => Navigator.of(context).pushNamed(Zaregoto.routeName)),
                      _functionButton(text: '使い方\nガイド', icon: Icons.question_mark, onPressed: () => Navigator.of(context).pushNamed(Tukaikata.routeName)),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // ===== ログイン後機能 =====
                  if (ref.watch(currentLoginStatusProvider) != CurrentLoginStatus.notLoggedIn)
                    Wrap(
                      // ★修正2: Wrapの間隔調整
                      spacing: 5.0,
                      runSpacing: 10.0,
                      alignment: WrapAlignment.spaceAround,
                      children: [
                        _functionButton(text: 'シフト', icon: Icons.event_note, onPressed: () => Navigator.of(context).pushNamed(ShiftScreen.routeName)),
                        _functionButton(text: '規定', icon: Icons.book, onPressed: () => Navigator.of(context).pushNamed(Kitei.routeName)),
                        _functionButton(text: '展示', icon: Icons.library_books, onPressed: () => Navigator.of(context).pushNamed(Tenzikitei.routeName)),
                        _functionButton(text: '学審', icon: Icons.collections_bookmark_outlined, onPressed: () => Navigator.of(context).pushNamed(Gakusin.routeName)),
                      ],
                    ),

                  // ===== 管理者機能 =====
                  if (ref.watch(currentLoginStatusProvider) == CurrentLoginStatus.loggedInAdmin)
                    Padding(
                      padding: const EdgeInsets.only(top: 10.0),
                      child: Wrap(
                        // ★修正2: Wrapの間隔調整
                        spacing: 5.0,
                        runSpacing: 10.0,
                        alignment: WrapAlignment.spaceAround,
                        children: [
                          _functionButton(text: "体育祭結果更新", icon: Icons.sports, onPressed: () => Navigator.of(context).pushNamed(UpdateResultScreen.routeName)),
                          _functionButton(text: "通知を送る", icon: Icons.send, onPressed: () => Navigator.of(context).pushNamed(SendNotificationScreen.routeName)),
                        ],
                      ),
                    ),

                  // ===== 横スクロールカード =====
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: ListView(
                      itemExtent: 300,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(left: 5),
                      children: [
                        // Menucard(title: '挨拶', img: 'assets/images/home/S__15613976.jpg', onTap: () => Navigator.of(context).pushNamed(Aisatu.routeName)),
                        // Menucard(title: '15役', img: 'assets/images/home/15yaku.JPG', onTap: () => Navigator.of(context).pushNamed(Yaku.routeName)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}