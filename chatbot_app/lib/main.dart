import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const MyApp());

const kPrimary = Color(0xFF6C5CE7);
const kPrimaryDark = Color(0xFF4834A8);
const kAccent = Color(0xFF00D9A5);
const kDark = Color(0xFF15152B);
const kBg = Color(0xFFF7F6FD);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline AI Chatbot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: kPrimary,
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        fontFamily: 'Segoe UI',
      ),
      home: const LoginScreen(),
    );
  }
}

class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryDark, kPrimary],
        ),
      ),
      child: child,
    );
  }
}

InputDecoration fieldDecoration(String hint, IconData icon) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
    prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
    filled: true,
    fillColor: Colors.white.withOpacity(0.12),
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: kAccent, width: 1.5),
    ),
  );
}

Widget glowButton(String text, VoidCallback onTap, {bool loading = false}) {
  return SizedBox(
    width: double.infinity,
    height: 52,
    child: ElevatedButton(
      onPressed: loading ? null : onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: kAccent,
        foregroundColor: kDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
      ),
      child: loading
          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: kDark, strokeWidth: 2.2))
          : Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
    ),
  );
}

// ---------------- LOGIN SCREEN ----------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;
  bool obscure = true;
  String? error;

  Future<void> login() async {
    setState(() { loading = true; error = null; });
    try {
      final res = await http.post(
        Uri.parse('http://127.0.0.1:5000/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': emailCtrl.text.trim(), 'password': passCtrl.text}),
      );
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => DashboardScreen(name: data['name'] ?? 'User'),
        ));
      } else {
        setState(() => error = data['message'] ?? 'Login failed');
      }
    } catch (e) {
      setState(() => error = 'Could not connect to server. Is app.py running?');
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56, height: 56,
                        decoration: BoxDecoration(
                          color: kAccent.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: kAccent.withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.bolt_rounded, color: kAccent, size: 28),
                      ),
                      const SizedBox(height: 24),
                      const Text('Welcome back', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 6),
                      Text('Sign in to your offline AI assistant', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                      const SizedBox(height: 28),
                      TextField(
                        controller: emailCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: fieldDecoration('Email address', Icons.alternate_email_rounded),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: passCtrl,
                        obscureText: obscure,
                        style: const TextStyle(color: Colors.white),
                        decoration: fieldDecoration('Password', Icons.lock_outline_rounded).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                color: Colors.white.withOpacity(0.6), size: 19),
                            onPressed: () => setState(() => obscure = !obscure),
                          ),
                        ),
                      ),
                      if (error != null) Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(error!, style: const TextStyle(color: Color(0xFFFF8A8A), fontSize: 12)),
                        ),
                      ),
                      const SizedBox(height: 26),
                      glowButton('Sign In', login, loading: loading),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("Don't have an account? ", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
                            child: const Text('Create one', style: TextStyle(color: kAccent, fontSize: 13, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- SIGNUP SCREEN ----------------
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;
  bool obscure = true;
  String? error;

  Future<void> signup() async {
    setState(() { loading = true; error = null; });
    try {
      final res = await http.post(
        Uri.parse('http://127.0.0.1:5000/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': nameCtrl.text.trim(),
          'email': emailCtrl.text.trim(),
          'password': passCtrl.text,
        }),
      );
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => DashboardScreen(name: nameCtrl.text.trim()),
        ));
      } else {
        setState(() => error = data['message'] ?? 'Signup failed');
      }
    } catch (e) {
      setState(() => error = 'Could not connect to server. Is app.py running?');
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 4, left: 4,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white.withOpacity(0.15)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Create account', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 6),
                          Text('Set up your offline AI assistant', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                          const SizedBox(height: 28),
                          TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: fieldDecoration('Full name', Icons.person_outline_rounded)),
                          const SizedBox(height: 14),
                          TextField(controller: emailCtrl, style: const TextStyle(color: Colors.white), decoration: fieldDecoration('Email address', Icons.alternate_email_rounded)),
                          const SizedBox(height: 14),
                          TextField(
                            controller: passCtrl,
                            obscureText: obscure,
                            style: const TextStyle(color: Colors.white),
                            decoration: fieldDecoration('Password', Icons.lock_outline_rounded).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    color: Colors.white.withOpacity(0.6), size: 19),
                                onPressed: () => setState(() => obscure = !obscure),
                              ),
                            ),
                          ),
                          if (error != null) Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.red.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                              child: Text(error!, style: const TextStyle(color: Color(0xFFFF8A8A), fontSize: 12)),
                            ),
                          ),
                          const SizedBox(height: 26),
                          glowButton('Create Account', signup, loading: loading),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Already have an account? ', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: const Text('Sign in', style: TextStyle(color: kAccent, fontSize: 13, fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- DASHBOARD SCREEN ----------------
class DashboardScreen extends StatelessWidget {
  final String name;
  const DashboardScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50, height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [kPrimaryDark, kPrimary]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hi, $name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kDark)),
                        const Text('Welcome back', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.logout_rounded, color: Colors.red.withOpacity(0.8), size: 16),
                          const SizedBox(width: 6),
                          Text('Log out', style: TextStyle(color: Colors.red.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [kPrimaryDark, kPrimary]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(color: kAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.wifi_off_rounded, color: kAccent),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text('AI model is running 100% locally. No internet needed.',
                          style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              const Text('Quick actions', style: TextStyle(fontWeight: FontWeight.w700, color: kDark, fontSize: 15)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _dashCard(context, icon: Icons.chat_bubble_rounded, label: 'Start Chat', color: kPrimary,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())))),
                  const SizedBox(width: 14),
                  Expanded(child: _dashCard(context, icon: Icons.history_rounded, label: 'History', color: kAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dashCard(BuildContext context, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Column(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kDark)),
          ],
        ),
      ),
    );
  }
}

// ---------------- CHAT SCREEN ----------------
class ChatMessage {
  final String role;
  final String content;
  ChatMessage(this.role, this.content);
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [
    ChatMessage('assistant', 'Hello! I am your offline AI assistant. How can I help you today?'),
  ];
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _loading = false;

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      messages.add(ChatMessage('user', text));
      _loading = true;
    });
    _ctrl.clear();
    _scrollToBottom();

    try {
      final res = await http.post(
        Uri.parse('http://127.0.0.1:5000/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': text}),
      );
      final reply = jsonDecode(res.body)['reply'] ?? 'No response';
      setState(() {
        messages.add(ChatMessage('assistant', reply));
        _loading = false;
      });
    } catch (e) {
      setState(() {
        messages.add(ChatMessage('assistant', 'Error: could not connect to local server.'));
        _loading = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(8, 50, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [kPrimaryDark, kPrimary]),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: kAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.smart_toy_rounded, color: kAccent, size: 20),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('OfflineBot', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    Row(
                      children: [
                        Icon(Icons.circle, color: kAccent, size: 8),
                        SizedBox(width: 5),
                        Text('Running locally', style: TextStyle(color: kAccent, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length + (_loading ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (i == messages.length && _loading) return _typingBubble();
                return _messageBubble(messages[i]);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(24)),
                    child: TextField(
                      controller: _ctrl,
                      onSubmitted: sendMessage,
                      decoration: const InputDecoration(
                        hintText: 'Ask anything...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: () => sendMessage(_ctrl.text),
                  child: Container(
                    width: 46, height: 46,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [kPrimaryDark, kPrimary]),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageBubble(ChatMessage m) {
    final isUser = m.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
            decoration: BoxDecoration(
              gradient: isUser ? const LinearGradient(colors: [kPrimaryDark, kPrimary]) : null,
              color: isUser ? null : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Text(m.content, style: TextStyle(color: isUser ? Colors.white : kDark, fontSize: 14, height: 1.4)),
          ),
          if (!isUser)
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 4),
              child: GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: m.content));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Copied!'),
                      duration: Duration(seconds: 2),
                      backgroundColor: kPrimary,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kPrimary.withOpacity(0.3)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4)],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.copy_rounded, size: 13, color: kPrimary),
                      SizedBox(width: 4),
                      Text('Copy', style: TextStyle(fontSize: 11, color: kPrimary, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _typingBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary)),
      ),
    );
  }
}

// ---------------- HISTORY SCREEN ----------------
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> messages = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final res = await http.get(Uri.parse('http://127.0.0.1:5000/history'));
      final data = jsonDecode(res.body);
      setState(() {
        messages = data.reversed.toList();
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(8, 50, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [kPrimaryDark, kPrimary]),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(width: 8),
                const Text('Chat History', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                const Spacer(),
                const Icon(Icons.history_rounded, color: kAccent),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator(color: kPrimary))
                : messages.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chat_bubble_outline_rounded, size: 60, color: Colors.grey),
                            SizedBox(height: 12),
                            Text('No chat history yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
                            SizedBox(height: 6),
                            Text('Start a conversation to see it here', style: TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (ctx, i) {
                          final msg = messages[i];
                          final isUser = msg['role'] == 'user';
                          return Align(
                            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 5),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                              decoration: BoxDecoration(
                                gradient: isUser ? const LinearGradient(colors: [kPrimaryDark, kPrimary]) : null,
                                color: isUser ? null : Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(14),
                                  topRight: const Radius.circular(14),
                                  bottomLeft: Radius.circular(isUser ? 14 : 4),
                                  bottomRight: Radius.circular(isUser ? 4 : 14),
                                ),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(msg['content'] ?? '',
                                      style: TextStyle(color: isUser ? Colors.white : kDark, fontSize: 13, height: 1.4)),
                                  const SizedBox(height: 4),
                                  Text(
                                    isUser ? 'You' : 'OfflineBot',
                                    style: TextStyle(
                                      color: isUser ? Colors.white.withOpacity(0.6) : Colors.grey,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
