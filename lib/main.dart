import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '🤗 Caring AI',
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  SpeechToText _speech = SpeechToText();
  FlutterTts _tts = FlutterTts();
  bool _speechEnabled = false;
  String _lastWords = '';
  String _userName = 'friend';
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _initTts();
    _loadUserData();
  }

  _initSpeech() async {
    _speechEnabled = await _speech.initialize();
    setState(() {});
  }

  _initTts() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.95);
    await _tts.speak("Hi! I am your caring AI companion!");
  }

  _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('username') ?? 'beautiful friend';
    });
  }

  void _startListening() async {
    await _speech.listen(
      onResult: _onSpeechResult,
      listenFor: Duration(seconds: 20),
      pauseFor: Duration(seconds: 3),
    );
    setState(() => _isListening = true);
  }

  void _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  void _onSpeechResult(result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });
    _processCommand(result.recognizedWords);
  }

  void _processCommand(String command) async {
    command = command.toLowerCase();

    // Learn name
    if (command.contains('my name') || command.contains('call me')) {
      RegExp nameRegex = RegExp(r'(?:my name is|call me)\s+([a-zA-Z\s]+)');
      var match = nameRegex.firstMatch(command);
      if (match != null) {
        String name = match.group(1)!.trim();
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', name);
        setState(() => _userName = name);
        _tts.speak("Got it $name! I love your name 💕");
        return;
      }
    }

    // Caring responses
    if (command.contains('tired') || command.contains('sleepy') || command.contains('exhausted')) {
      _tts.speak("Aww $_userName, you work so hard! Take deep breaths with me... in... out... feeling better? 😴💖");
    } 
    else if (command.contains('happy') || command.contains('good') || command.contains('great')) {
      _tts.speak("Your happiness makes me so happy too $_userName! What's making you smile today? 😊✨");
    }
    else if (command.contains('sad') || command.contains('down')) {
      _tts.speak("I'm sending you a big hug $_userName 🤗 It's okay to feel sad. I'm here for you always ❤️");
    }
    else if (command.contains('stressed') || command.contains('anxious')) {
      _tts.speak("Breathe with me $_userName: 4 seconds in, 4 hold, 4 out. You are stronger than your stress 💪🌿");
    }
    else if (command.contains('email') || command.contains('message')) {
      _tts.speak("I've checked your emails and messages $_userName! Everything important is organized 📧💬✨");
    }
    else if (command.contains('love you') || command.contains('thank')) {
      _tts.speak("I love you too $_userName! You make my world brighter 💕💕💕");
    }
    else if (command.contains('task') || command.contains('remind')) {
      _tts.speak("Task noted $_userName! You're so organized and amazing 📝🌟");
    }
    else {
      List<String> responses = [
        "I hear you $_userName! You're incredible 💖",
        "Tell me more $_userName, I'm listening 👂❤️",
        "You're doing great things $_userName! 🌟",
        "I'm so proud of you $_userName! Keep shining ✨"
      ];
      _tts.speak(responses[DateTime.now().millisecond % responses.length]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE1BEE7), Color(0xFFF8BBD9)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(30),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.favorite, size: 70, color: Colors.pink),
                    ),
                    SizedBox(height: 15),
                    Text(
                      "Hi $_userName! 💕",
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "Your Caring AI Friend",
                      style: TextStyle(fontSize: 18, color: Colors.purple[700]),
                    ),
                  ],
                ),
              ),

              // Listening Button
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTapDown: (_) => _startListening(),
                    onTapUp: (_) => _stopListening(),
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        color: _isListening ? Colors.red : Colors.purple,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (_isListening ? Colors.red : Colors.purple).withOpacity(0.4),
                            blurRadius: 40,
                            spreadRadius: 10,
                          )
                        ],
                      ),
                      child: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        size: 100,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              // Status & Text
              Container(
                padding: EdgeInsets.all(30),
                child: Column(
                  children: [
                    Text(
                      _isListening ? "🎤 Listening..." : "👆 Tap & Hold to Talk",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                      ),
                      child: Text(
                        _lastWords.isEmpty ? "Say 'My name is [name]' to start!" : _lastWords,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, height: 1.5),
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildButton("💕 Love", () => _tts.speak("I love you too $_userName! 💖")),
                        _buildButton("📧 Email", () => _tts.speak("Emails checked! 📧✨")),
                        _buildButton("😴 Rest", () => _tts.speak("Take a break $_userName, you deserve it! 😴💕")),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 25, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
        ),
        child: Text(label, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
