import 'package:material_ui/material_ui.dart';

import 'theme.dart';

typedef AuthHandler = Future<String?> Function(
  String username,
  String password,
);

enum AuthAction { login, signUp }

Future<void> showAuthDialog(
  BuildContext context, {
  required AuthHandler onLogin,
  required AuthHandler onSignUp,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.28),
    builder: (context) => AuthDialog(onLogin: onLogin, onSignUp: onSignUp),
  );
}

class AuthDialog extends StatefulWidget {
  final AuthHandler onLogin;
  final AuthHandler onSignUp;

  const AuthDialog({super.key, required this.onLogin, required this.onSignUp});

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog>
    with SingleTickerProviderStateMixin {
  static const String _defaultHint =
      'Enter your details, then drag the card onto Login or Sign Up.';

  final _username = TextEditingController();
  final _password = TextEditingController();
  final _cardKey = GlobalKey();
  final _signUpKey = GlobalKey();
  final _loginKey = GlobalKey();

  late final AnimationController _fly;

  AuthAction? _activeAction;
  Offset _flyDelta = Offset.zero;
  bool _dragging = false;
  bool _done = false;
  bool _isError = false;
  String _message = _defaultHint;

  bool get _busy => _activeAction != null;

  @override
  void initState() {
    super.initState();
    _fly = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  @override
  void dispose() {
    _fly.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _setMessage(String text, {bool error = false}) {
    setState(() {
      _message = text;
      _isError = error;
    });
  }

  Future<void> _onDrop(AuthAction action) async {
    if (_busy) return;

    final username = _username.text.trim();
    final password = _password.text;
    if (username.isEmpty || password.isEmpty) {
      _setMessage('Enter a username and password first.', error: true);
      return;
    }

    final targetKey = action == AuthAction.login ? _loginKey : _signUpKey;
    final cardBox = _cardKey.currentContext?.findRenderObject() as RenderBox?;
    final targetBox =
        targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (cardBox == null || targetBox == null) return;
    final cardCenter = cardBox.localToGlobal(cardBox.size.center(Offset.zero));
    final targetCenter = targetBox.localToGlobal(
      targetBox.size.center(Offset.zero),
    );

    setState(() {
      _activeAction = action;
      _flyDelta = targetCenter - cardCenter;
      _isError = false;
      _message = action == AuthAction.login
          ? 'Logging you in…'
          : 'Creating your account…';
    });

    await _fly.forward(from: 0);
    if (!mounted) return;

    final handler = action == AuthAction.login
        ? widget.onLogin
        : widget.onSignUp;
    final error = await handler(username, password);
    if (!mounted) return;

    if (error != null) {
      _setMessage(error, error: true);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      await _fly.reverse();
      if (!mounted) return;
      setState(() => _activeAction = null);
      return;
    }

    setState(() {
      _done = true;
      _message = action == AuthAction.login
          ? 'Welcome back!'
          : 'Account created. Welcome!';
    });
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 28, 28, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: AppColors.easyTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      size: 40,
                      color: AppColors.easy,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 36,
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          _message,
                          key: ValueKey(_message),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            color: _isError
                                ? AppColors.error
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 270,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 11, child: _buildCard()),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 9,
                          child: Column(
                            children: [
                              Expanded(
                                child: _buildTarget(
                                  action: AuthAction.signUp,
                                  targetKey: _signUpKey,
                                  icon: Icons.person_add_alt_1_outlined,
                                  label: 'Sign Up',
                                  hoverLabel: 'Release to sign up',
                                  doneLabel: 'Signed up',
                                ),
                              ),
                              const SizedBox(height: 16),
                              Expanded(
                                child: _buildTarget(
                                  action: AuthAction.login,
                                  targetKey: _loginKey,
                                  icon: Icons.login,
                                  label: 'Login',
                                  hoverLabel: 'Release to log in',
                                  doneLabel: 'Logged in',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                tooltip: 'Close',
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard() {
    return AnimatedBuilder(
      animation: _fly,
      builder: (context, _) {
        final v = _fly.value;
        final compress = Curves.easeOutCubic.transform(
          (v / 0.5).clamp(0.0, 1.0).toDouble(),
        );
        final travel = Curves.easeInCubic.transform(
          ((v - 0.35) / 0.65).clamp(0.0, 1.0).toDouble(),
        );

        final sx = 1.0 - 0.78 * compress - 0.14 * travel;
        final sy = 1.0 - 0.60 * compress - 0.30 * travel;

        return Opacity(
          opacity: 1.0 - 0.85 * travel,
          child: Transform.translate(
            offset: _flyDelta * travel,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(sx, sy, 1),
              child: _credentialsCard(
                contentOpacity: 1.0 - compress,
                fileOpacity: compress,
                sx: sx,
                sy: sy,
                travel: travel,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _credentialsCard({
    required double contentOpacity,
    required double fileOpacity,
    required double sx,
    required double sy,
    required double travel,
  }) {
    Widget face({bool dim = false}) => Opacity(
      opacity: dim ? 0.4 : 1.0,
      child: _CardFace(
        contentOpacity: contentOpacity,
        fileOpacity: fileOpacity,
        sx: sx,
        sy: sy,
        travel: travel,
      ),
    );

    return Stack(
      key: _cardKey,
      children: [
        Positioned.fill(
          child: Draggable<String>(
            data: 'credentials',
            maxSimultaneousDrags: _busy ? 0 : 1,
            dragAnchorStrategy: (draggable, context, position) =>
                const Offset(80, 54),
            onDragStarted: () => setState(() => _dragging = true),
            onDragEnd: (_) {
              if (mounted) setState(() => _dragging = false);
            },
            feedback: _FileFeedback(username: _username.text.trim()),
            childWhenDragging: face(dim: true),
            child: face(),
          ),
        ),
        Positioned(
          left: 22,
          right: 22,
          top: 40,
          child: Opacity(
            opacity: contentOpacity * (_dragging ? 0.4 : 1.0),
            child: Column(
              children: [
                _field(_username, 'Username'),
                const SizedBox(height: 12),
                _field(_password, 'Password', obscure: true),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String hint, {
    bool obscure = false,
  }) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );

    return TextField(
      controller: controller,
      obscureText: obscure,
      enabled: !_busy,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      onChanged: (_) {
        if (_isError && !_busy) _setMessage(_defaultHint);
      },
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: AppColors.textTertiary,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 12,
        ),
        border: border(AppColors.border, 1),
        enabledBorder: border(AppColors.border, 1),
        disabledBorder: border(AppColors.border, 1),
        focusedBorder: border(AppColors.ink, 1.2),
      ),
    );
  }

  Widget _buildTarget({
    required AuthAction action,
    required Key targetKey,
    required IconData icon,
    required String label,
    required String hoverLabel,
    required String doneLabel,
  }) {
    final isActive = _activeAction == action;

    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => !_busy,
      onAcceptWithDetails: (_) => _onDrop(action),
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (!_busy) {
              _setMessage(
                action == AuthAction.login
                    ? 'Drag the card here to log in.'
                    : 'Drag the card here to sign up.',
              );
            }
          },
          child: AnimatedBuilder(
            animation: _fly,
            builder: (context, _) {
              final highlighted = hovering || isActive;
              final shownLabel = (isActive && _done)
                  ? doneLabel
                  : (hovering ? hoverLabel : label);

              return AnimatedContainer(
                key: targetKey,
                duration: const Duration(milliseconds: 160),
                decoration: BoxDecoration(
                  color: highlighted ? Colors.white : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: CustomPaint(
                  painter: _DashedBorderPainter(
                    color: highlighted ? AppColors.ink : AppColors.borderStrong,
                    radius: 16,
                    strokeWidth: highlighted ? 1.5 : 1,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          (isActive && _done)
                              ? Icons.check_circle_outline
                              : icon,
                          size: 24,
                          color: highlighted
                              ? AppColors.ink
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          shownLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                        ),
                        SizedBox(
                          height: 14,
                          child: (isActive && !_done)
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: SizedBox(
                                    width: 70,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(2),
                                      child: LinearProgressIndicator(
                                        value: _fly.value,
                                        minHeight: 3,
                                        backgroundColor: AppColors.border,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _CardFace extends StatelessWidget {
  final double contentOpacity;
  final double fileOpacity;
  final double sx;
  final double sy;
  final double travel;

  const _CardFace({
    required this.contentOpacity,
    required this.fileOpacity,
    required this.sx,
    required this.sy,
    required this.travel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.paperBorder),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Opacity(
                opacity: contentOpacity,
                child: CustomPaint(
                  painter: _DashedBorderPainter(
                    color: AppColors.ink,
                    radius: 8,
                    strokeWidth: 1,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.drag_indicator,
                          size: 14,
                          color: AppColors.ink,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Drag Me',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Opacity(
              opacity: fileOpacity,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(1 / sx, 1 / sy, 1),
                child: Transform.scale(
                  scale: 1.0 - 0.5 * travel,
                  child: const Icon(
                    Icons.description_outlined,
                    size: 34,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FileFeedback extends StatelessWidget {
  final String username;

  const _FileFeedback({required this.username});

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Transform.rotate(
        angle: -0.06,
        child: Container(
          width: 160,
          height: 108,
          decoration: BoxDecoration(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.paperBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.description_outlined,
                size: 30,
                color: AppColors.ink,
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  username.isEmpty ? 'Your details' : username,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                '••••••••',
                style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    this.strokeWidth = 1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    ).deflate(strokeWidth / 2);
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 6).clamp(0.0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + 4;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth;
}
