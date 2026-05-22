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
          // Usamos círculos de color sólido con opacidad y un gran blur encima.
          // Esto garantiza compatibilidad perfecta y renderizado nativo en Flutter Web.
          Positioned(
            top: -120,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: brandBlue.withOpacity(0.55),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -80,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: brandGreen.withOpacity(0.4),
              ),
            ),
          ),
          Positioned(
            top: 220,
            left: -120,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: brandBlue.withOpacity(0.3),
              ),
            ),
          ),
          
          // Desenfoque general que convierte los círculos en auras líquidas brillantes
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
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
                            color: Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.12),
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
                                  fillColor: Colors.white.withOpacity(0.03),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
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
                                  fillColor: Colors.white.withOpacity(0.03),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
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
                                      color: Colors.red.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: Colors.red.withOpacity(0.3)),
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

                              // Botón de Login Estilo Vidrio / Gradiente Premium (Pill)
                              RxBuilder<bool>(
                                reactive: authController.isLoading,
                                builder: (context, loading) {
                                  return Container(
                                    width: double.infinity,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(26), // Forma de píldora
                                      gradient: const LinearGradient(
                                        colors: [brandBlue, brandGreen],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: brandGreen.withOpacity(0.35),
                                          blurRadius: 15,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(26),
                                        onTap: loading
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
                                        child: Center(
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
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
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

                    // Modo Demostración Rápida (Glassmorphic pills elegantes)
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
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(23),
                              color: Colors.white.withOpacity(0.04),
                              border: Border.all(
                                color: const Color(0xFFFF007F).withOpacity(0.3),
                                width: 1.2,
                              ),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(23),
                                onTap: () {
                                  authController.loginDemoBypass('customer');
                                  context.go('/dashboard');
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.person_outline_rounded, size: 16, color: Color(0xFFFF007F)),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Rol Cliente',
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            height: 46,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(23),
                              color: Colors.white.withOpacity(0.04),
                              border: Border.all(
                                color: const Color(0xFF39FF14).withOpacity(0.3),
                                width: 1.2,
                              ),
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(23),
                                onTap: () {
                                  authController.loginDemoBypass('admin');
                                  context.go('/dashboard');
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.storefront_outlined, size: 16, color: Color(0xFF39FF14)),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Rol Comercio',
                                      style: GoogleFonts.outfit(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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

    // Ajustamos la traslación para centrarlo perfectamente
    canvas.save();
    canvas.translate(w * 0.02, 0);

    // Dibujamos las 3 ondas de velocidad de la izquierda
    final pathWave1 = Path()
      ..moveTo(w * 0.15, h * 0.42)
      ..quadraticBezierTo(w * 0.28, h * 0.40, w * 0.35, h * 0.44)
      ..quadraticBezierTo(w * 0.25, h * 0.46, w * 0.17, h * 0.47)
      ..close();
    canvas.drawPath(pathWave1, paintBlue);

    final pathWave2 = Path()
      ..moveTo(w * 0.07, h * 0.52)
      ..quadraticBezierTo(w * 0.23, h * 0.50, w * 0.33, h * 0.54)
      ..quadraticBezierTo(w * 0.21, h * 0.56, w * 0.11, h * 0.57)
      ..close();
    canvas.drawPath(pathWave2, paintBlue);

    final pathWave3 = Path()
      ..moveTo(w * 0.13, h * 0.62)
      ..quadraticBezierTo(w * 0.25, h * 0.60, w * 0.29, h * 0.64)
      ..quadraticBezierTo(w * 0.21, h * 0.66, w * 0.15, h * 0.66)
      ..close();
    canvas.drawPath(pathWave3, paintBlue);

    // Dibujamos el bucle de la 'D' (lado derecho)
    final pathLoop = Path()
      ..fillType = PathFillType.evenOdd;
    
    // Contorno exterior
    pathLoop.moveTo(w * 0.30, h * 0.30);
    pathLoop.quadraticBezierTo(w * 0.35, h * 0.30, w * 0.45, h * 0.30);
    pathLoop.cubicTo(w * 0.68, h * 0.30, w * 0.68, h * 0.80, w * 0.45, h * 0.80);
    pathLoop.quadraticBezierTo(w * 0.35, h * 0.80, w * 0.27, h * 0.80);
    pathLoop.close();
    
    // Contorno interior (agujero transparente)
    pathLoop.moveTo(w * 0.36, h * 0.40);
    pathLoop.lineTo(w * 0.43, h * 0.40);
    pathLoop.cubicTo(w * 0.54, h * 0.40, w * 0.54, h * 0.70, w * 0.43, h * 0.70);
    pathLoop.lineTo(w * 0.33, h * 0.70);
    pathLoop.close();

    canvas.drawPath(pathLoop, paintBlue);

    // Dibujamos la flecha / checkmark verde cruzando el logo
    final pathCheck = Path()
      ..moveTo(w * 0.38, h * 0.54)
      ..lineTo(w * 0.47, h * 0.62)
      ..lineTo(w * 0.70, h * 0.34);
    canvas.drawPath(pathCheck, paintGreen);

    // Punta de la flecha verde (top right)
    final paintArrowHead = Paint()
      ..color = const Color(0xFF1FAF72)
      ..style = PaintingStyle.fill;
    final pathArrow = Path()
      ..moveTo(w * 0.70, h * 0.34)
      ..lineTo(w * 0.59, h * 0.36)
      ..lineTo(w * 0.68, h * 0.45)
      ..close();
    canvas.drawPath(pathArrow, paintArrowHead);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


