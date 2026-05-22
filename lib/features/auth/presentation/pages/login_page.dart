import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/antigravity/antigravity.dart';
import '../controllers/auth_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = ControllerProvider.of<AuthController>(context);

    // Colores corporativos de DashPay
    const brandBlue = Color(0xFF194F90);
    const brandGreen = Color(0xFF1FAF72);
    
    // Colores del Ecosistema Dark Glass
    const backgroundColor = Color(0xFF070710); // Ultra oscuro
    const textGrey = Colors.white70;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // ── FONDO DE LÍQUIDOS/GRADIENTES (Aura Glow) ────────────────
          Positioned(
            top: -150,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    brandBlue.withValues(alpha: 0.6),
                    brandBlue.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    brandGreen.withValues(alpha: 0.5),
                    brandGreen.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 250,
            left: -150,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    brandBlue.withValues(alpha: 0.4),
                    brandBlue.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          
          // Efecto de desenfoque general para el fondo líquido
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
              child: const SizedBox.shrink(),
            ),
          ),

          // ── CONTENIDO ──────────────────────────────────────────────
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo centralizado de DashPay
                    const DashPayLogo(size: 90),
                    const SizedBox(height: 16),
                    Text(
                      'DashPay',
                      style: GoogleFonts.outfit(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Retail inteligente y pagos automatizados',
                      style: GoogleFonts.outfit(
                        color: textGrey,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 36),

                    // Tarjeta Glassmorphic
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Iniciar Sesión',
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 24),

                              // Email Field
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Correo electrónico',
                                  labelStyle: const TextStyle(color: Colors.white60),
                                  prefixIcon: const Icon(Icons.email_outlined, color: brandGreen),
                                  filled: true,
                                  fillColor: Colors.white.withValues(alpha: 0.03),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(color: brandGreen, width: 1.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Password Field
                              TextFormField(
                                controller: _passwordController,
                                obscureText: true,
                                style: const TextStyle(color: Colors.white),
                                decoration: InputDecoration(
                                  labelText: 'Contraseña',
                                  labelStyle: const TextStyle(color: Colors.white60),
                                  prefixIcon: const Icon(Icons.lock_outlined, color: brandGreen),
                                  filled: true,
                                  fillColor: Colors.white.withValues(alpha: 0.03),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: const BorderSide(color: brandGreen, width: 1.5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Olvidaste contraseña
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () => context.push('/auth/forgot-password'),
                                  child: Text(
                                    '¿Olvidaste tu contraseña?',
                                    style: GoogleFonts.outfit(
                                      color: brandGreen,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Alerta de error
                              RxBuilder<String?>(
                                reactive: authController.errorMessage,
                                builder: (context, error) {
                                  if (error == null) return const SizedBox.shrink();
                                  return Container(
                                    width: double.infinity,
                                    margin: const EdgeInsets.only(bottom: 20),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            error,
                                            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                              // Botón de Login (Gradient)
                              RxBuilder<bool>(
                                reactive: authController.isLoading,
                                builder: (context, loading) {
                                  return Container(
                                    width: double.infinity,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: const LinearGradient(
                                        colors: [brandBlue, brandGreen],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: brandGreen.withValues(alpha: 0.3),
                                          blurRadius: 12,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: loading
                                          ? null
                                          : () async {
                                              final ok = await authController.login(
                                                _emailController.text,
                                                _passwordController.text,
                                              );
                                              if (ok && context.mounted) {
                                                context.go('/dashboard');
                                              }
                                            },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: loading
                                          ? const SizedBox(
                                              height: 24,
                                              width: 24,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : Text(
                                              'Iniciar Sesión',
                                              style: GoogleFonts.outfit(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Modo Demostración Rápida (Glassmorphic look)
                    Text(
                      '⎯⎯⎯⎯   MODO DEMOSTRACIÓN RÁPIDA   ⎯⎯⎯⎯',
                      style: GoogleFonts.outfit(
                        color: Colors.white30,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              authController.loginDemoBypass('customer');
                              context.go('/dashboard');
                            },
                            icon: const Icon(Icons.person_outline_rounded, size: 18),
                            label: const Text('Rol Cliente'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFFF007F),
                              backgroundColor: const Color(0xFFFF007F).withValues(alpha: 0.05),
                              side: BorderSide(color: const Color(0xFFFF007F).withValues(alpha: 0.3)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              authController.loginDemoBypass('admin');
                              context.go('/dashboard');
                            },
                            icon: const Icon(Icons.storefront_outlined, size: 18),
                            label: const Text('Rol Comercio'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF39FF14),
                              backgroundColor: const Color(0xFF39FF14).withValues(alpha: 0.05),
                              side: BorderSide(color: const Color(0xFF39FF14).withValues(alpha: 0.3)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              textStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Registro
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '¿No tienes una cuenta? ',
                          style: GoogleFonts.outfit(color: textGrey, fontSize: 14),
                        ),
                        TextButton(
                          onPressed: () => context.push('/auth/register'),
                          child: Text(
                            'Regístrate aquí',
                            style: GoogleFonts.outfit(
                              color: brandGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DashPayLogo extends StatelessWidget {
  final double size;
  const DashPayLogo({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DashPayLogoPainter(),
      ),
    );
  }
}

class _DashPayLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintBlue = Paint()
      ..color = const Color(0xFF194F90)
      ..style = PaintingStyle.fill;

    final paintGreen = Paint()
      ..color = const Color(0xFF1FAF72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final double w = size.width;
    final double h = size.height;

    // Draw the 3 waves on the left
    final pathWave1 = Path()
      ..moveTo(w * 0.22, h * 0.40)
      ..quadraticBezierTo(w * 0.35, h * 0.38, w * 0.42, h * 0.42)
      ..quadraticBezierTo(w * 0.32, h * 0.44, w * 0.24, h * 0.45)
      ..close();
    canvas.drawPath(pathWave1, paintBlue);

    final pathWave2 = Path()
      ..moveTo(w * 0.14, h * 0.50)
      ..quadraticBezierTo(w * 0.30, h * 0.48, w * 0.40, h * 0.52)
      ..quadraticBezierTo(w * 0.28, h * 0.54, w * 0.18, h * 0.55)
      ..close();
    canvas.drawPath(pathWave2, paintBlue);

    final pathWave3 = Path()
      ..moveTo(w * 0.20, h * 0.60)
      ..quadraticBezierTo(w * 0.32, h * 0.58, w * 0.36, h * 0.62)
      ..quadraticBezierTo(w * 0.28, h * 0.64, w * 0.22, h * 0.64)
      ..close();
    canvas.drawPath(pathWave3, paintBlue);

    // Draw the D loop (right side)
    final pathLoop = Path()
      ..fillType = PathFillType.evenOdd;
    
    // Outer D shape
    pathLoop.moveTo(w * 0.37, h * 0.28);
    pathLoop.quadraticBezierTo(w * 0.42, h * 0.28, w * 0.50, h * 0.28);
    pathLoop.cubicTo(w * 0.72, h * 0.28, w * 0.72, h * 0.78, w * 0.50, h * 0.78);
    pathLoop.quadraticBezierTo(w * 0.42, h * 0.78, w * 0.34, h * 0.78);
    pathLoop.close();
    
    // Inner D shape (punches hole)
    pathLoop.moveTo(w * 0.43, h * 0.38);
    pathLoop.lineTo(w * 0.48, h * 0.38);
    pathLoop.cubicTo(w * 0.58, h * 0.38, w * 0.58, h * 0.68, w * 0.48, h * 0.68);
    pathLoop.lineTo(w * 0.40, h * 0.68);
    pathLoop.close();

    canvas.drawPath(pathLoop, paintBlue);

    // Draw the green checkmark/arrow
    final pathCheck = Path()
      ..moveTo(w * 0.44, h * 0.52)
      ..lineTo(w * 0.52, h * 0.60)
      ..lineTo(w * 0.74, h * 0.32);
    canvas.drawPath(pathCheck, paintGreen);

    // Draw the arrow head at the end of the checkmark
    final paintArrowHead = Paint()
      ..color = const Color(0xFF1FAF72)
      ..style = PaintingStyle.fill;
    final pathArrow = Path()
      ..moveTo(w * 0.74, h * 0.32)
      ..lineTo(w * 0.64, h * 0.32)
      ..lineTo(w * 0.74, h * 0.42)
      ..close();
    canvas.drawPath(pathArrow, paintArrowHead);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

