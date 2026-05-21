import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pretty_qr_code/pretty_qr_code.dart';
import 'package:http/http.dart' as http;

import '../../../../core/antigravity/antigravity.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../bloc/billing_bloc.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final Rx<bool> _isProcessing = Rx<bool>(false);
  final Rx<String?> _errorMessage = Rx<String?>(null);
  
  // Estados de Transacción DashPay
  final Rx<String?> _transactionId = Rx<String?>(null);
  final Rx<String?> _transactionCode = Rx<String?>(null);
  final Rx<String?> _qrToken = Rx<String?>(null);
  final Rx<String> _paymentStatus = Rx<String>('CART'); // 'CART' | 'PENDING' | 'PAID' | 'VERIFIED'

  @override
  void dispose() {
    _isProcessing.dispose();
    _errorMessage.dispose();
    _transactionId.dispose();
    _transactionCode.dispose();
    _qrToken.dispose();
    _paymentStatus.dispose();
    super.dispose();
  }

  Future<void> _processDashPayCheckout(BuildContext context, BillingState billingState) async {
    final auth = ControllerProvider.of<AuthController>(context);
    
    // IDs Semilla obligatorios de DashPay
    final customerId = auth.currentUserId.value ?? 'a0000000-0000-0000-0000-000000000001';
    final storeId = auth.storeId.value ?? 'b0000000-0000-0000-0000-000000000001';

    _isProcessing.value = true;
    _errorMessage.value = null;

    final baseUrl = const bool.fromEnvironment('dart.vm.product')
        ? 'http://127.0.0.1:8000'
        : 'http://10.0.2.2:8000';

    try {
      // 1. Mapear los items del BLoC de Facturación al payload del Backend
      final List<Map<String, dynamic>> itemsPayload = billingState.cartItems.map((item) {
        return {
          'id': item.product.id,
          'name': item.product.name,
          'barcode': item.product.barcode,
          'price': item.product.price,
          'quantity': item.quantity,
        };
      }).toList();

      final checkoutPayload = {
        'customer_id': customerId,
        'store_id': storeId,
        'items': itemsPayload,
        'payment_method': 'bancaribe',
      };

      // 2. Enviar petición de creación de transacción (POST /checkout)
      final checkoutRes = await http.post(
        Uri.parse('$baseUrl/api/v1/payments/checkout'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(checkoutPayload),
      );

      if (checkoutRes.statusCode != 201) {
        final errData = jsonDecode(checkoutRes.body);
        throw Exception(errData['detail'] ?? 'Error al procesar el checkout en el servidor.');
      }

      final checkoutData = jsonDecode(checkoutRes.body);
      final txId = checkoutData['transaction_id'] as String;
      final txCode = checkoutData['transaction_code'] as String;

      _transactionId.value = txId;
      _transactionCode.value = txCode;
      _paymentStatus.value = 'PENDING';

      // 3. Simulación automática del Webhook Bancaribe para autorizar el pago
      final webhookPayload = {
        'transaction_code': txCode,
        'bank_reference': 'BANC-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
        'authorization_code': 'AUTH-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
        'amount': checkoutData['total'] as double,
        'status': 'approved',
        'webhook_secret': 'bancaribe_super_secret_webhook_key_2026', // Secreto de seguridad
      };

      final webhookRes = await http.post(
        Uri.parse('$baseUrl/api/v1/payments/bancaribe-webhook'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(webhookPayload),
      );

      if (webhookRes.statusCode != 200) {
        final errData = jsonDecode(webhookRes.body);
        throw Exception(errData['detail'] ?? 'Error al validar el pago con Bancaribe.');
      }

      final webhookData = jsonDecode(webhookRes.body);
      _qrToken.value = webhookData['qr_token'] as String;
      _paymentStatus.value = 'PAID';

      // Vibración de éxito táctil
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Pago aprobado por Bancaribe con éxito!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
      _paymentStatus.value = 'CART';
    } finally {
      _isProcessing.value = false;
    }
  }

  Future<void> _simulateGuardExitVerify(BuildContext context) async {
    final txId = _transactionId.value;
    if (txId == null) return;

    _isProcessing.value = true;
    _errorMessage.value = null;

    final baseUrl = const bool.fromEnvironment('dart.vm.product')
        ? 'http://127.0.0.1:8000'
        : 'http://10.0.2.2:8000';

    try {
      // Simular al guardia escaneando el QR y llamando a verify-qr
      final res = await http.get(
        Uri.parse('$baseUrl/api/v1/payments/verify-qr/$txId?qr_token=${_qrToken.value}&guard_id=guard-001'),
      );

      if (res.statusCode != 200) {
        final errData = jsonDecode(res.body);
        throw Exception(errData['detail'] ?? 'Error al verificar la salida.');
      }

      _paymentStatus.value = 'VERIFIED';

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Salida verificada y autorizada por el guardia de seguridad!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
    } finally {
      _isProcessing.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    const borderColor = Color(0xFF26263B);
    const backgroundColor = Color(0xFF0F0F1A);
    const cardColor = Color(0xFF161624);
    const primaryColor = Color(0xFF00E6FF);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        context.read<BillingBloc>().add(ClearCartEvent());
        context.go('/dashboard');
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text(
            'Checkout DashPay',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () {
              context.read<BillingBloc>().add(ClearCartEvent());
              context.go('/dashboard');
            },
          ),
        ),
        body: BlocBuilder<BillingBloc, BillingState>(
          builder: (context, billingState) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Column(
                      children: [
                        // Tabla de Productos con Estética Oscura Premium
                        Container(
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: borderColor),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Table(
                              border: const TableBorder(
                                horizontalInside: BorderSide(color: borderColor),
                                bottom: BorderSide(color: borderColor),
                              ),
                              children: [
                                TableRow(
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF1E1E2F),
                                  ),
                                  children: [
                                    _buildHeaderCell('Producto', TextAlign.left),
                                    _buildHeaderCell('Precio', TextAlign.right),
                                    _buildHeaderCell('Total', TextAlign.right),
                                  ],
                                ),
                                ...billingState.cartItems.map((item) {
                                  return TableRow(
                                    children: [
                                      _buildDataCell('${item.quantity} x ${item.product.name}', TextAlign.left),
                                      _buildDataCell('\$${item.product.price.toStringAsFixed(2)}', TextAlign.right, isSubtitle: true),
                                      _buildDataCell('\$${item.total.toStringAsFixed(2)}', TextAlign.right, isBold: true),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),

                        // Alerta de Error
                        RxBuilder<String?>(
                          reactive: _errorMessage,
                          builder: (context, error) {
                            if (error == null) return const SizedBox.shrink();
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded, color: Colors.red),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(error, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        // Sección Dinámica de QR y Salida (Muestra el QR del recibo firmado)
                        RxBuilder<String>(
                          reactive: _paymentStatus,
                          builder: (context, status) {
                            if (status == 'CART' || status == 'PENDING') {
                              return const SizedBox.shrink();
                            }
                            
                            if (status == 'VERIFIED') {
                              return Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: const Color(0xFF39FF14).withValues(alpha: 0.3)),
                                ),
                                child: const Column(
                                  children: [
                                    Icon(Icons.verified_rounded, color: Color(0xFF39FF14), size: 64),
                                    SizedBox(height: 16),
                                    Text(
                                      '¡SALIDA AUTORIZADA!',
                                      style: TextStyle(color: Color(0xFF39FF14), fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Tu transacción ha sido completamente verificada en el punto de control. ¡Gracias por usar DashPay!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.white70, fontSize: 13),
                                    ),
                                  ],
                                ),
                              );
                            }

                            // Estado 'PAID' (Muestra el QR firmado para salir)
                            return Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: borderColor),
                              ),
                              child: Column(
                                children: [
                                  const Icon(Icons.qr_code_2_rounded, color: primaryColor, size: 36),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'PASE DE SALIDA DIGITAL',
                                    style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                  ),
                                  const SizedBox(height: 6),
                                  RxBuilder<String?>(
                                    reactive: _transactionCode,
                                    builder: (context, code) {
                                      return Text(
                                        'Código: ${code ?? ""}',
                                        style: const TextStyle(color: primaryColor, fontSize: 13, fontWeight: FontWeight.bold),
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  
                                  // El QR autogenera su payload usando el JWT firmado del webhook bancario
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    width: 200,
                                    height: 200,
                                    child: PrettyQrView.data(
                                      data: _qrToken.value ?? '',
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Muestra este código QR al guardia en la puerta de salida para autorizar la liberación del inventario.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white60, fontSize: 12),
                                  ),
                                  const SizedBox(height: 24),
                                  
                                  // Botón de Simulación de Escaneo del Guardia
                                  OutlinedButton.icon(
                                    onPressed: () => _simulateGuardExitVerify(context),
                                    icon: const Icon(Icons.security_rounded, size: 18),
                                    label: const Text('Simular Guardia (Escanear Salida)'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF39FF14),
                                      side: const BorderSide(color: Color(0xFF39FF14)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // Fixed Bottom Bar
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'TOTAL NETO (IVA 16%)',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white38, letterSpacing: 1.1),
                          ),
                          Text(
                            '\$${billingState.totalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      // Render del botón principal según el estado de la pasarela
                      RxBuilder<String>(
                        reactive: _paymentStatus,
                        builder: (context, status) {
                          if (status == 'PAID' || status == 'VERIFIED') {
                            return SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  context.read<BillingBloc>().add(ClearCartEvent());
                                  context.go('/dashboard');
                                },
                                icon: const Icon(Icons.home_rounded),
                                label: const Text('VOLVER AL DASHBOARD', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryColor,
                                  foregroundColor: backgroundColor,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                              ),
                            );
                          }

                          return RxBuilder<bool>(
                            reactive: _isProcessing,
                            builder: (context, loading) {
                              return SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton.icon(
                                  onPressed: loading ? null : () => _processDashPayCheckout(context, billingState),
                                  icon: const Icon(Icons.bolt_rounded),
                                  label: loading
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(color: backgroundColor, strokeWidth: 2.5),
                                        )
                                      : const Text('PAGAR CON BANCARIBE', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: backgroundColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderCell(String text, TextAlign align) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Text(
        text.toUpperCase(),
        textAlign: align,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
          color: Colors.white30,
        ),
      ),
    );
  }

  Widget _buildDataCell(String text, TextAlign align, {bool isBold = false, bool isSubtitle = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Text(
        text,
        textAlign: align,
        style: TextStyle(
          fontSize: isSubtitle ? 12 : 14,
          fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          color: isSubtitle ? Colors.white38 : Colors.white,
        ),
      ),
    );
  }
}
