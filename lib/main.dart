// lib/main.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// Root app
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interactive Signup',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.purple,
        brightness: Brightness.light,
      ),
      home: const SignupFlow(),
    );
  }
}

/// Top-level signup flow that manages multi-step flow
class SignupFlow extends StatefulWidget {
  const SignupFlow({super.key});

  @override
  State<SignupFlow> createState() => _SignupFlowState();
}

class _SignupFlowState extends State<SignupFlow> with TickerProviderStateMixin {
  // step: 0 = form, 1 = confirmation (review), 2 = welcome
  int _step = 0;

  // controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _pwdCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  // avatar options
  final List<String> _avatars = ['😊', '🚀', '😎', '🌟', '🐱'];
  String _selectedAvatar = '😊';

  bool _obscure = true;
  bool _loading = false;

  // animations
  late final AnimationController _cardController;
  late final Animation<double> _cardAnim;

  @override
  void initState() {
    super.initState();
    _cardController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _cardAnim = CurvedAnimation(parent: _cardController, curve: Curves.easeOutBack);
    _cardController.forward();
  }

  @override
  void dispose() {
    _cardController.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _pwdCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter your name';
    if (v.trim().length < 2) return 'Too short';
    return null;
  }

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter your email';
    final value = v.trim();
    if (!RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$').hasMatch(value)) {
      return 'Invalid email';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Please enter password';
    if (v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  String? _validateConfirm(String? v) {
    if (v == null || v.isEmpty) return 'Please confirm password';
    if (v != _pwdCtrl.text) return 'Passwords do not match';
    return null;
  }

  void _goToConfirmation() {
    // validate form first
    if (_formKey.currentState!.validate()) {
      setState(() => _step = 1);
      _cardController.reset();
      _cardController.forward();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Fix the errors first'),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _completeSignup() async {
    setState(() => _loading = true);
    // simulate signup call
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _loading = false);

    // go to welcome screen (full page)
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) => WelcomeScreen(name: _nameCtrl.text.trim(), avatar: _selectedAvatar),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final horizontal = width > 900 ? 140.0 : (width > 600 ? 40.0 : 16.0);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFF9C27B0), Color(0xFFF8EAF6)], stops: [0.0, 0.35, 1.0], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 24),
              child: ScaleTransition(
                scale: _cardAnim,
                child: _buildStepCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepCard() {
    switch (_step) {
      case 0:
        return _signupFormCard();
      case 1:
        return _confirmationCard();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _signupFormCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Create Account', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('A fun, secure signup — animated and friendly.', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 14),

            // avatar picker
            Align(alignment: Alignment.centerLeft, child: Text('Pick an avatar', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[800]))),
            const SizedBox(height: 8),
            Row(children: _avatars.map((e) {
              final selected = e == _selectedAvatar;
              return GestureDetector(
                onTap: () => setState(() => _selectedAvatar = e),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected ? Colors.deepPurple.withOpacity(0.12) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: selected ? Border.all(color: Colors.deepPurple, width: 1.4) : null,
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 22)),
                ),
              );
            }).toList()),
            const SizedBox(height: 12),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    validator: _validateName,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.person), labelText: 'Full name'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailCtrl,
                    validator: _validateEmail,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.email), labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pwdCtrl,
                    validator: _validatePassword,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(prefixIcon: const Icon(Icons.lock), labelText: 'Password', suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _obscure = !_obscure))),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _confirmCtrl,
                    validator: _validateConfirm,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline), labelText: 'Confirm password'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // interactive hint / micro-feedback
            Row(children: [
              const Icon(Icons.info_outline, size: 18, color: Colors.purple),
              const SizedBox(width: 8),
              Expanded(child: Text('Tip: Use a strong password (6+ chars). Choose an avatar to personalize your welcome!', style: TextStyle(color: Colors.grey[700]))),
            ]),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _goToConfirmation,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Review'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _confirmationCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Confirm Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Check your info below. Tap "Edit" to go back, or "Create Account" to finish.', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 14),
          // preview row
          Row(children: [
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.deepPurple.withOpacity(0.08)), child: Text(_selectedAvatar, style: const TextStyle(fontSize: 26))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_nameCtrl.text.trim().isEmpty ? 'No name' : _nameCtrl.text.trim(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(_emailCtrl.text.trim().isEmpty ? 'No email' : _emailCtrl.text.trim(), style: const TextStyle(color: Colors.black54)),
            ])),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() => _step = 0);
                  _cardController.reset();
                  _cardController.forward();
                },
                icon: const Icon(Icons.edit),
                label: const Text('Edit'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _completeSignup,
                icon: _loading ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check),
                label: Text(_loading ? 'Creating...' : 'Create Account'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              // cancel and go back to form
              setState(() => _step = 0);
              _cardController.reset();
              _cardController.forward();
            },
            child: const Text('Cancel'),
          ),
        ]),
      ),
    );
  }
}

/// WELCOME SCREEN — shows confetti animation then fades in the personalized card
class WelcomeScreen extends StatefulWidget {
  final String name;
  final String avatar;
  const WelcomeScreen({super.key, required this.name, required this.avatar});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with TickerProviderStateMixin {
  late final AnimationController _confettiController;
  late final AnimationController _contentController;
  bool _showContent = false;
  final Random _rnd = Random();

  late final List<_ConfettiPiece> _pieces;

  @override
  void initState() {
    super.initState();
    _confettiController = AnimationController(vsync: this, duration: const Duration(seconds: 3));
    _contentController = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

    // generate pieces
    _pieces = List.generate(28, (i) {
      final dx = _rnd.nextDouble();
      final size = 6.0 + _rnd.nextDouble() * 10;
      final speed = 1.0 + _rnd.nextDouble() * 1.6;
      final hue = _rnd.nextInt(360);
      final rotation = _rnd.nextDouble() * pi * 2;
      final xDrift = -60 + _rnd.nextDouble() * 120;
      final delay = _rnd.nextDouble() * 0.6;
      return _ConfettiPiece(dx: dx, size: size, speed: speed, hue: hue, rotation: rotation, xDrift: xDrift, delay: delay);
    });

    _confettiController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _showContent = true);
        _contentController.forward();
      }
    });

    _confettiController.forward();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.name.isEmpty ? 'Friend' : widget.name;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFF9C27B0), Color(0xFFF8EAF6)], stops: [0.0, 0.35, 1.0], begin: Alignment.topLeft, end: Alignment.bottomRight),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // confetti painter layer
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _confettiController,
                  builder: (context, _) => CustomPaint(
                    painter: _ConfettiPainter(pieces: _pieces, progress: _confettiController.value),
                    child: Container(),
                  ),
                ),
              ),

              // content centered (hidden until confetti done)
              Center(
                child: FadeTransition(
                  opacity: _contentController,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.9, end: 1.0).animate(CurvedAnimation(parent: _contentController, curve: Curves.elasticOut)),
                    child: _showContent ? _welcomeCard(displayName, widget.avatar) : const SizedBox.shrink(),
                  ),
                ),
              ),

              // back button (top-left)
              Positioned(left: 12, top: 12, child: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.of(context).pop())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _welcomeCard(String name, String avatar) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 26.0),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.deepPurple.withOpacity(0.08)), child: Text(avatar, style: const TextStyle(fontSize: 44))),
          const SizedBox(height: 12),
          const Text('Welcome,', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 6),
          Text(name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
          const SizedBox(height: 12),
          const Text('Account created successfully. Enjoy the experience!', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(), style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple), child: const Text('Continue')),
        ]),
      ),
    );
  }
}

/// Confetti particle data
class _ConfettiPiece {
  final double dx;
  final double size;
  final double speed;
  final int hue;
  final double rotation;
  final double xDrift;
  final double delay;
  _ConfettiPiece({required this.dx, required this.size, required this.speed, required this.hue, required this.rotation, required this.xDrift, required this.delay});
}

/// Painter draws confetti rectangles; progress 0..1
class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiPiece> pieces;
  final double progress;
  _ConfettiPainter({required this.pieces, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    for (var piece in pieces) {
      final effective = ((progress - piece.delay) / (1.0 - piece.delay)).clamp(0.0, 1.0);
      if (effective <= 0) continue;
      final x = piece.dx * size.width + piece.xDrift * sin(effective * pi * 2) * 0.6;
      final y = effective * size.height * (0.4 + piece.speed * 0.9);
      final rect = Rect.fromCenter(center: Offset(x, y), width: piece.size, height: piece.size * 0.6);
      p.color = HSLColor.fromAHSL(1.0, piece.hue.toDouble(), 0.6, 0.55).toColor();
      canvas.save();
      canvas.translate(rect.center.dx, rect.center.dy);
      canvas.rotate(piece.rotation * effective * 0.8);
      canvas.translate(-rect.center.dx, -rect.center.dy);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(piece.size * 0.12)), p);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.progress != progress;
}
