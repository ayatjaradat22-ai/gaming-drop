import 'dart:math';
import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum GameState { selection, playing, discussion, voting, revealPlayer, guessing, leaderboard }

class BraAlSalfaGame extends StatefulWidget {
  @override
  _BraAlSalfaGameState createState() => _BraAlSalfaGameState();
}

class _BraAlSalfaGameState extends State<BraAlSalfaGame> {
  // الهوية البصرية: اللون الأحمر الأساسي
  final Color primaryRed = const Color(0xFFE52D27);
  final Color darkRed = const Color(0xFF8E0E00);
  final Color accentWhite = Colors.white;

  Map<String, List<String>> categories = {
    "أكل 🥘": ["منسف", "كنافة", "شاورما", "مقلوبة", "فلافل", "مسخن", "برجر", "بيتزا", "كبة", "برياني"],
    "أماكن 📍": ["سيتي mall", "قلعة عمان", "البحر الميت", "وسط البلد", "البتراء", "عجلون", "العقبة", "وادي رم"],
    "مشاهير 🌟": ["محمد صلاح", "ميسي", "كريستيانو", "أبو فلة", "عمرو دياب", "نانسي جرم", "شاكيرا"],
    "ماركات 🏷️": ["نايكي", "أديداس", "زارا", "غوتشي", "رولكس", "أبل", "سامسونج", "مرسيدس"],
    "أجهزة 📱": ["آيفون", "بلايستيشن", "لابتوب", "تلفزيون", "ساعة ذكية", "كاميرا", "آيباد"],
    "عام 🌍": ["باص سريع", "جامعة التكنولوجيا", "توجيهي", "سوق الجمعة", "الدوار السابع", "صوبة غاز"],
  };

  String selectedCategory = "عام 🌍";
  String currentTopic = "";
  int spyIndex = 0;
  int currentPlayerIndex = 0;
  int totalPlayers = 3;
  bool showWord = false;
  GameState gameState = GameState.selection;

  List<TextEditingController> nameControllers = [];
  List<int> scores = [];
  List<String> guessOptions = [];
  
  Timer? _timer;
  int _start = 60;

  @override
  void initState() {
    super.initState();
    _updateControllers();
  }

  void _updateControllers() {
    setState(() {
      nameControllers = List.generate(totalPlayers, (index) => 
        (index < nameControllers.length) ? nameControllers[index] : TextEditingController(text: "لاعب ${index + 1}")
      );
      scores = List.generate(totalPlayers, (index) => (index < scores.length) ? scores[index] : 0);
    });
  }

  void startGame() {
    FocusScope.of(context).unfocus();
    _timer?.cancel();
    setState(() {
      List<String> topics = categories[selectedCategory]!;
      int topicIdx = Random().nextInt(topics.length);
      currentTopic = topics[topicIdx];
      spyIndex = Random().nextInt(totalPlayers);
      currentPlayerIndex = 0;
      showWord = false;
      gameState = GameState.playing;
      guessOptions = ([currentTopic] + (List.from(topics)..remove(currentTopic)..shuffle()).take(3).toList().cast<String>())..shuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // الصورة الخلفية الجديدة
          Positioned.fill(
            child: Image.asset(
              'image/read.png',
              fit: BoxFit.cover,
            ),
          ),
          // طبقة داكنة خفيفة جداً للحفاظ على جمالية الصورة مع وضوح النصوص
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.1),
            ),
          ),
          SafeArea(
            child: Center(
              child: _buildCurrentScreen(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (gameState) {
      case GameState.selection: return _buildSelectionScreen();
      case GameState.playing: return _buildPlayingScreen();
      case GameState.discussion: return _buildDiscussionScreen();
      case GameState.voting: return _buildVotingScreen();
      case GameState.revealPlayer: return _buildRevealPlayerScreen();
      case GameState.guessing: return _buildGuessingScreen();
      case GameState.leaderboard: return _buildLeaderboardScreen();
    }
  }

  // --- Screens Implementation ---

  Widget _buildSelectionScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 25),
      child: Column(
        children: [
          const StaticTitle(text: "برا السالفة", fontSize: 55),
          const SizedBox(height: 5),
          const Text("THE LEGENDARY EDITION", style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 40),
          _buildGlassCard(
            child: Column(children: [
              const Text("عدد اللاعبين", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
              Text("$totalPlayers", style: TextStyle(fontSize: 45, color: primaryRed, fontWeight: FontWeight.w900)),
              Slider(
                value: totalPlayers.toDouble(), min: 3, max: 10, divisions: 7,
                activeColor: primaryRed, inactiveColor: Colors.black12,
                onChanged: (val) => setState(() { totalPlayers = val.toInt(); _updateControllers(); }),
              ),
            ]),
          ),
          const SizedBox(height: 30),
          ...List.generate(totalPlayers, (index) => _buildModernInput(nameControllers[index], "اللاعب ${index + 1}")),
          const SizedBox(height: 35),
          const Text("ملف الفئات", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: categories.keys.map((cat) {
              bool isSelected = selectedCategory == cat;
              return GestureDetector(
                onTap: () => setState(() => selectedCategory = cat),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: isSelected ? Colors.white : Colors.white24, width: 2),
                  ),
                  child: Text(cat, style: TextStyle(color: isSelected ? primaryRed : Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 50),
          _buildNeonButton("ابدأ اللعب 🔥", startGame),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildPlayingScreen() {
    String name = nameControllers[currentPlayerIndex].text;
    bool isSpy = currentPlayerIndex == spyIndex;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("تحديد الهوية", style: TextStyle(color: Colors.white70, fontSize: 16, letterSpacing: 4)),
        Text(name, style: const TextStyle(fontSize: 60, color: Colors.white, fontWeight: FontWeight.w900)),
        const SizedBox(height: 50),
        _buildGlassCard(
          padding: 50,
          child: Column(
            children: [
              if (showWord) ...[
                Text(isSpy ? "🕵️‍♂️ أنت برا السالفة!" : "✅ أنت داخل السالفة", 
                    style: TextStyle(fontSize: 26, color: primaryRed, fontWeight: FontWeight.w900)),
                const SizedBox(height: 30),
                Text(isSpy ? "أنت لا تعرف الكلمة!\nحاول الانسجام معهم بذكاء." : "الكلمة السرية هي:\n$currentTopic",
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, color: Colors.black87, fontWeight: FontWeight.w600, height: 1.5)),
              ] else 
                const Text("اضغط للكشف عن ملفك السري", textAlign: TextAlign.center, style: TextStyle(fontSize: 20, color: Colors.black54, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const SizedBox(height: 70),
        _buildNeonButton(showWord ? "تم الحفظ 🔐" : "كشف الملف 📂", () {
          if (!showWord) HapticFeedback.vibrate();
          setState(() {
            if (!showWord) { showWord = true; }
            else {
              if (currentPlayerIndex < totalPlayers - 1) { 
                currentPlayerIndex++; showWord = false; 
              } else { 
                gameState = GameState.discussion;
                _start = 60;
                _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
                  if (_start == 0) { timer.cancel(); HapticFeedback.heavyImpact(); }
                  else { setState(() => _start--); }
                });
              }
            }
          });
        }),
      ],
    );
  }

  Widget _buildDiscussionScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("مرحلة الاستجواب 🔦", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2)),
        const SizedBox(height: 50),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(width: 260, height: 260, child: CircularProgressIndicator(value: _start / 60, strokeWidth: 15, color: Colors.white, backgroundColor: Colors.white10)),
            Text("$_start", style: const TextStyle(fontSize: 110, color: Colors.white, fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 70),
        _buildNeonButton("إنهاء وتصويت 🗳️", () { _timer?.cancel(); setState(() => gameState = GameState.voting); }),
      ],
    );
  }

  Widget _buildVotingScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const StaticTitle(text: "من الجاسوس؟", fontSize: 35),
        const SizedBox(height: 40),
        Expanded(
          child: ListView.builder(
            itemCount: totalPlayers,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              child: _buildNeonButton(nameControllers[i].text, () {
                setState(() => gameState = GameState.revealPlayer);
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRevealPlayerScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("🕵️‍♂️🔫💰", style: TextStyle(fontSize: 85)),
        const SizedBox(height: 40),
        const Text("الجاسوس الحقيقي هو:", style: TextStyle(fontSize: 24, color: Colors.white70)),
        const SizedBox(height: 10),
        Text(nameControllers[spyIndex].text, style: const TextStyle(fontSize: 75, color: Colors.white, fontWeight: FontWeight.w900, shadows: [Shadow(color: Colors.black54, blurRadius: 25)])),
        const SizedBox(height: 80),
        _buildNeonButton("تخمين الكلمة 🧐", () => setState(() => gameState = GameState.guessing)),
      ],
    );
  }

  Widget _buildGuessingScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("ما هي السالفة الحقيقية؟", textAlign: TextAlign.center, style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.w900)),
        const SizedBox(height: 40),
        ...guessOptions.map((option) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          child: _buildNeonButton(option, () {
            setState(() {
              if (option == currentTopic) scores[spyIndex] += 100;
              else { for (int i = 0; i < totalPlayers; i++) if (i != spyIndex) scores[i] += 50; }
              gameState = GameState.leaderboard;
            });
          }),
        )).toList(),
      ],
    );
  }

  Widget _buildLeaderboardScreen() {
    List<int> indices = List.generate(totalPlayers, (i) => i);
    indices.sort((a, b) => scores[b].compareTo(scores[a]));
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const StaticTitle(text: "النتائج", fontSize: 45),
        const SizedBox(height: 40),
        ...indices.map((idx) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 15)]),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(nameControllers[idx].text, style: TextStyle(color: primaryRed, fontSize: 26, fontWeight: FontWeight.w900)),
            Text("${scores[idx]} XP", style: const TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold)),
          ]),
        )).toList(),
        const SizedBox(height: 60),
        _buildNeonButton("العودة للرئيسية 🔄", () {
          setState(() {
            gameState = GameState.selection;
          });
        }),
      ],
    );
  }

  // --- Helpers ---

  Widget _buildGlassCard({required Widget child, double padding = 30}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      margin: const EdgeInsets.symmetric(horizontal: 30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(35),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 30, offset: const Offset(0, 15))],
      ),
      child: child,
    );
  }

  Widget _buildModernInput(TextEditingController controller, String hint) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white30, width: 1.5),
      ),
      child: TextField(
        controller: controller,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(border: InputBorder.none, hintText: hint, hintStyle: const TextStyle(color: Colors.white38)),
      ),
    );
  }

  Widget _buildNeonButton(String text, VoidCallback onPressed) {
    return Container(
      width: 300,
      height: 75,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(40),
        boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white, 
          foregroundColor: primaryRed, 
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
          elevation: 0,
        ),
        onPressed: onPressed,
        child: Text(text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      ),
    );
  }

  @override
  void dispose() { _timer?.cancel(); for (var c in nameControllers) c.dispose(); super.dispose(); }
}

class StaticTitle extends StatelessWidget {
  final String text;
  final double fontSize;
  const StaticTitle({required this.text, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        color: Colors.white,
        fontWeight: FontWeight.w900,
        letterSpacing: 5,
        shadows: [
          Shadow(color: Colors.black.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
    );
  }
}
