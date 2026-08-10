import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const MyApp());

const kPrimary = Color(0xFF6366F1);
const kPrimaryDark = Color(0xFF4338CA);
const kPink = Color(0xFFEC4899);
const kPurple = Color(0xFFA855F7);
const kDark = Color(0xFF0A0A16);
const kBg = Color(0xFF0A0A16);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OfflineIQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: kPrimary, useMaterial3: true, scaffoldBackgroundColor: kBg),
      home: const LoginScreen(),
    );
  }
}

// ---------------- LOGO ----------------
class OfflineIQLogo extends StatelessWidget {
  const OfflineIQLogo({super.key});
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 80, height: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFEC4899)]),
          boxShadow: [BoxShadow(color: const Color(0xFF6366F1).withOpacity(0.5), blurRadius: 28, spreadRadius: 2, offset: const Offset(0, 8))],
        ),
        child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 42),
      ),
      const SizedBox(height: 14),
      RichText(text: const TextSpan(children: [
        TextSpan(text: 'Offline', style: TextStyle(color: Color(0xFF818CF8), fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.3)),
        TextSpan(text: 'IQ', style: TextStyle(color: Color(0xFFF472B6), fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.3)),
      ])),
      const SizedBox(height: 4),
      const Text('CHATBOT', style: TextStyle(color: Color(0x4DFFFFFF), fontSize: 11, letterSpacing: 3, fontWeight: FontWeight.w500)),
    ]);
  }
}

// ---------------- DARK BG ----------------
class DarkBg extends StatelessWidget {
  final Widget child;
  const DarkBg({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      color: kBg,
      child: Stack(children: [
        Positioned(top: -80, right: -80, child: Container(width: 280, height: 280, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [kPrimary.withOpacity(0.18), Colors.transparent])))),
        Positioned(bottom: -60, left: -60, child: Container(width: 220, height: 220, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [kPink.withOpacity(0.12), Colors.transparent])))),
        child,
      ]),
    );
  }
}

// ---------------- FIELD DECORATION ----------------
InputDecoration fieldDeco(String hint, IconData icon) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 13),
    prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.25), size: 19),
    filled: true, fillColor: Colors.white.withOpacity(0.05),
    contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.08))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: kPrimary.withOpacity(0.6), width: 1.5)),
  );
}

// ---------------- GRADIENT BUTTON ----------------
Widget gradientButton(String text, VoidCallback onTap, {bool loading = false}) {
  return SizedBox(
    width: double.infinity, height: 50,
    child: DecoratedBox(
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [kPrimary, kPurple, kPink]), borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.35), blurRadius: 16, offset: const Offset(0, 6))]),
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: loading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(text, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
      ),
    ),
  );
}

// ---------------- LOGIN ----------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false, obscure = true;
  String? error;

  Future<void> login() async {
    setState(() { loading = true; error = null; });
    try {
      final res = await http.post(Uri.parse('http://127.0.0.1:5000/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': emailCtrl.text.trim(), 'password': passCtrl.text}));
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => DashboardScreen(name: data['name'] ?? 'User', email: data['email'] ?? emailCtrl.text.trim()),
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
      body: DarkBg(child: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(mainAxisSize: MainAxisSize.min, children: [
          const OfflineIQLogo(),
          const SizedBox(height: 36),
          const Text('Welcome back', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 6),
          Text('Sign in to your AI assistant', style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 13)),
          const SizedBox(height: 28),
          TextField(controller: emailCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: fieldDeco('Email address', Icons.alternate_email_rounded)),
          const SizedBox(height: 12),
          TextField(controller: passCtrl, obscureText: obscure, style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: fieldDeco('Password', Icons.lock_outline_rounded).copyWith(
              suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white.withOpacity(0.3), size: 18),
                onPressed: () => setState(() => obscure = !obscure)))),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 12),
            child: Container(width: double.infinity, padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.withOpacity(0.2))),
              child: Text(error!, style: const TextStyle(color: Color(0xFFFF8A8A), fontSize: 12)))),
          const SizedBox(height: 20),
          gradientButton('Sign In', login, loading: loading),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
            child: RichText(text: TextSpan(children: [
              TextSpan(text: "No account? ", style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13)),
              const TextSpan(text: 'Create one', style: TextStyle(color: Color(0xFF818CF8), fontSize: 13, fontWeight: FontWeight.w600)),
            ]))),
        ])),
      )))),
    );
  }
}

// ---------------- SIGNUP ----------------
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false, obscure = true;
  String? error;

  Future<void> signup() async {
    setState(() { loading = true; error = null; });
    try {
      final res = await http.post(Uri.parse('http://127.0.0.1:5000/signup'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'name': nameCtrl.text.trim(), 'email': emailCtrl.text.trim(), 'password': passCtrl.text}));
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        if (!mounted) return;
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => DashboardScreen(name: nameCtrl.text.trim(), email: emailCtrl.text.trim()),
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
      body: DarkBg(child: SafeArea(child: Stack(children: [
        Positioned(top: 4, left: 4, child: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: Colors.white), onPressed: () => Navigator.pop(context))),
        Center(child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(mainAxisSize: MainAxisSize.min, children: [
            const OfflineIQLogo(),
            const SizedBox(height: 36),
            const Text('Get started', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 6),
            Text('Set up your AI assistant', style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 13)),
            const SizedBox(height: 28),
            TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: fieldDeco('Full name', Icons.person_outline_rounded)),
            const SizedBox(height: 12),
            TextField(controller: emailCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), decoration: fieldDeco('Email address', Icons.alternate_email_rounded)),
            const SizedBox(height: 12),
            TextField(controller: passCtrl, obscureText: obscure, style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: fieldDeco('Password', Icons.lock_outline_rounded).copyWith(
                suffixIcon: IconButton(icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white.withOpacity(0.3), size: 18),
                  onPressed: () => setState(() => obscure = !obscure)))),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 12),
              child: Container(width: double.infinity, padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.withOpacity(0.2))),
                child: Text(error!, style: const TextStyle(color: Color(0xFFFF8A8A), fontSize: 12)))),
            const SizedBox(height: 20),
            gradientButton('Create Account', signup, loading: loading),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: RichText(text: TextSpan(children: [
                TextSpan(text: 'Already have an account? ', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 13)),
                const TextSpan(text: 'Sign in', style: TextStyle(color: Color(0xFF818CF8), fontSize: 13, fontWeight: FontWeight.w600)),
              ]))),
          ])),
        )),
      ]))),
    );
  }
}

// ---------------- DASHBOARD ----------------
class DashboardScreen extends StatelessWidget {
  final String name;
  final String email;
  const DashboardScreen({super.key, required this.name, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F3FB),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 52, height: 52,
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [kPrimary, kPurple, kPink]), borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]),
              child: Center(child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Hi, $name 👋', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF15152B))),
              const Text('Welcome back to OfflineIQ', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
            ])),
            InkWell(
              onTap: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false),
              borderRadius: BorderRadius.circular(10),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: Colors.red.withOpacity(0.08), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.red.withOpacity(0.15))),
                child: Row(children: [
                  Icon(Icons.logout_rounded, color: Colors.red.withOpacity(0.8), size: 16),
                  const SizedBox(width: 6),
                  Text('Log out', style: TextStyle(color: Colors.red.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w600)),
                ]))),
          ]),
          const SizedBox(height: 24),
          Container(
            width: double.infinity, padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: const Color(0xFF0A0A16), borderRadius: BorderRadius.circular(22),
              boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8))]),
            child: Stack(children: [
              Positioned(top: -40, right: -40, child: Container(width: 160, height: 160,
                decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [kPrimary.withOpacity(0.25), Colors.transparent])))),
              Row(children: [
                Container(width: 56, height: 56,
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [kPrimary, kPurple, kPink]), borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: kPrimary.withOpacity(0.5), blurRadius: 16)]),
                  child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 30)),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  RichText(text: const TextSpan(children: [
                    TextSpan(text: 'Offline', style: TextStyle(color: Color(0xFF818CF8), fontSize: 17, fontWeight: FontWeight.w700)),
                    TextSpan(text: 'IQ', style: TextStyle(color: Color(0xFFF472B6), fontSize: 17, fontWeight: FontWeight.w700)),
                    TextSpan(text: ' Chatbot', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                  ])),
                  const SizedBox(height: 4),
                  Text('Your AI assistant running entirely on your device', style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 12, height: 1.4)),
                  const SizedBox(height: 10),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFF4ADE80).withOpacity(0.12), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF4ADE80).withOpacity(0.3))),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.circle, color: Color(0xFF4ADE80), size: 7),
                      SizedBox(width: 6),
                      Text('Running locally • No internet needed', style: TextStyle(color: Color(0xFF4ADE80), fontSize: 10, fontWeight: FontWeight.w500)),
                    ])),
                ])),
              ]),
            ]),
          ),
          const SizedBox(height: 28),
          const Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF15152B), fontSize: 15)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _dashCard(context, Icons.chat_bubble_rounded, 'Start Chat', 'Talk to your offline AI',
              const LinearGradient(colors: [kPrimary, kPurple]), Colors.white,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(email: email))))),
            const SizedBox(width: 14),
            Expanded(child: _dashCard(context, Icons.history_rounded, 'History', 'View past conversations',
              const LinearGradient(colors: [kPink, kPurple]), Colors.white,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(email: email))))),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _statCard('100%', 'Offline', kPrimary)),
            const SizedBox(width: 10),
            Expanded(child: _statCard('0MB', 'Data Sent', kPurple)),
            const SizedBox(width: 10),
            Expanded(child: _statCard('Phi', 'AI Model', kPink)),
          ]),
        ]),
      )),
    );
  }

  Widget _dashCard(BuildContext context, IconData icon, String label, String subtitle, Gradient gradient, Color iconColor, VoidCallback onTap) {
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18),
      child: Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 48, height: 48,
            decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 4))]),
            child: Icon(icon, color: iconColor, size: 24)),
          const SizedBox(height: 14),
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF15152B))),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
        ])));
  }

  Widget _statCard(String value, String label, Color color) {
    return Container(padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
      child: Column(children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
      ]));
  }
}

// ---------------- CHAT MESSAGE ----------------
class ChatMessage {
  final String role;
  final String content;
  final bool isFile;
  final String? fileName;
  ChatMessage(this.role, this.content, {this.isFile = false, this.fileName});
}

// ---------------- CHAT SCREEN ----------------
class ChatScreen extends StatefulWidget {
  final String email;
  const ChatScreen({super.key, required this.email});
  @override State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [
    ChatMessage('assistant', 'Hello! I am OfflineIQ, your offline AI assistant. How can I help you today?')
  ];
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _loading = false;

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    setState(() { messages.add(ChatMessage('user', text)); _loading = true; });
    _ctrl.clear();
    _scrollToBottom();
    try {
      final res = await http.post(Uri.parse('http://127.0.0.1:5000/chat'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'message': text, 'email': widget.email}));
      final reply = jsonDecode(res.body)['reply'] ?? 'No response';
      setState(() { messages.add(ChatMessage('assistant', reply)); _loading = false; });
    } catch (e) {
      setState(() { messages.add(ChatMessage('assistant', 'Error: could not connect to local server.')); _loading = false; });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FD),
      body: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(8, 50, 20, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [kPrimaryDark, kPrimary, kPurple]),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
          ),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.arrow_back_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
            Container(width: 40, height: 40,
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 22)),
            const SizedBox(width: 12),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('OfflineIQ', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
              Row(children: [
                Icon(Icons.circle, color: Color(0xFF4ADE80), size: 8),
                SizedBox(width: 5),
                Text('Running locally', style: TextStyle(color: Color(0xFF4ADE80), fontSize: 11)),
              ]),
            ]),
          ]),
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
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
          decoration: BoxDecoration(color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, -2))]),
          child: Row(children: [
            // Text input
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: const Color(0xFFF7F6FD), borderRadius: BorderRadius.circular(24)),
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
            const SizedBox(width: 8),
            // Send button
            InkWell(
              onTap: () => sendMessage(_ctrl.text),
              child: Container(width: 46, height: 46,
                decoration: const BoxDecoration(gradient: LinearGradient(colors: [kPrimary, kPurple, kPink]), shape: BoxShape.circle),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20)),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _messageBubble(ChatMessage m) {
    final isUser = m.role == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
          decoration: BoxDecoration(
            gradient: isUser ? const LinearGradient(colors: [kPrimaryDark, kPrimary, kPurple]) : null,
            color: isUser ? null : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isUser ? 16 : 4), bottomRight: Radius.circular(isUser ? 4 : 16),
            ),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Text(m.content, style: TextStyle(color: isUser ? Colors.white : const Color(0xFF15152B), fontSize: 14, height: 1.4)),
        ),
        if (!isUser)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: m.content));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied!'), duration: Duration(seconds: 2), backgroundColor: kPrimary));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: kPrimary.withOpacity(0.3))),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.copy_rounded, size: 13, color: kPrimary),
                  SizedBox(width: 4),
                  Text('Copy', style: TextStyle(fontSize: 11, color: kPrimary, fontWeight: FontWeight.w500)),
                ]),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _typingBubble() {
    return Align(alignment: Alignment.centerLeft,
      child: Container(margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary))));
  }
}

// ---------------- HISTORY SCREEN ----------------
class HistoryScreen extends StatefulWidget {
  final String email;
  const HistoryScreen({super.key, required this.email});
  @override State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<dynamic> messages = [];
  bool loading = true;

  @override
  void initState() { super.initState(); loadHistory(); }

  Future<void> loadHistory() async {
    try {
      final encodedEmail = Uri.encodeComponent(widget.email);
      final res = await http.get(Uri.parse('http://127.0.0.1:5000/history?email=$encodedEmail'));
      final data = jsonDecode(res.body);
      setState(() { messages = List.from(data.reversed); loading = false; });
    } catch (e) { setState(() => loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FD),
      body: Column(children: [
        Container(
          padding: const EdgeInsets.fromLTRB(8, 50, 20, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [kPrimaryDark, kPrimary, kPurple]),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
          ),
          child: Row(children: [
            IconButton(icon: const Icon(Icons.arrow_back_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
            const SizedBox(width: 8),
            const Text('Chat History', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            const Spacer(),
            const Icon(Icons.history_rounded, color: Colors.white),
          ]),
        ),
        Expanded(child: loading
          ? const Center(child: CircularProgressIndicator(color: kPrimary))
          : messages.isEmpty
            ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.chat_bubble_outline_rounded, size: 60, color: Colors.grey),
                SizedBox(height: 12),
                Text('No chat history yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
                SizedBox(height: 6),
                Text('Start a conversation to see it here', style: TextStyle(color: Colors.grey, fontSize: 13)),
              ]))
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
                        gradient: isUser ? const LinearGradient(colors: [kPrimaryDark, kPrimary, kPurple]) : null,
                        color: isUser ? null : Colors.white,
                        borderRadius: BorderRadius.only(topLeft: const Radius.circular(14), topRight: const Radius.circular(14), bottomLeft: Radius.circular(isUser ? 14 : 4), bottomRight: Radius.circular(isUser ? 4 : 14)),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(msg['content'] ?? '', style: TextStyle(color: isUser ? Colors.white : const Color(0xFF15152B), fontSize: 13, height: 1.4)),
                        const SizedBox(height: 4),
                        Text(isUser ? 'You' : 'OfflineIQ', style: TextStyle(color: isUser ? Colors.white.withOpacity(0.5) : Colors.grey, fontSize: 10)),
                      ]),
                    ),
                  );
                }),
        ),
      ]),
    );
  }
}