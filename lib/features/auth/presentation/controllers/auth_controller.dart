import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/antigravity/antigravity.dart';

/// Controlador Antigravity para gestionar la autenticación y enrutamiento global (Auth Guard).
class AuthController extends ReactiveController {
  final SupabaseClient _client;

  AuthController({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  // ── Estados Reactivos ──────────────────────────────────
  final isLoading = Rx<bool>(false);
  final errorMessage = Rx<String?>(null);
  final userRole = Rx<String?>(null); // 'customer' | 'admin' (store)
  final storeId = Rx<String?>(null); // Guardado si es un admin/tienda
  final storeName = Rx<String?>(null);
  final currentUserId = Rx<String?>(null);
  final fullName = Rx<String>('Cliente Demo');
  final shouldResetPassword = Rx<bool>(false);

  @override
  List<Rx> get reactives => [
        isLoading,
        errorMessage,
        userRole,
        storeId,
        storeName,
        currentUserId,
        fullName,
        shouldResetPassword,
      ];

  @override
  void onInit() {
    // Al inicializar el controlador, verificar si hay una sesión activa de Supabase
    final session = _client.auth.currentSession;
    if (session != null) {
      _loadUserProfile(session.user);
    }

    // Escuchador nativo para capturar Deep Links de recuperación de contraseña
    _client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        shouldResetPassword.value = true;
      }
    });
  }

  /// Carga el perfil del usuario autenticado y determina su rol y tienda vinculada.
  Future<void> _loadUserProfile(User user) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      currentUserId.value = user.id;

      // 1. Buscar en la tabla 'profiles' por email o auth_id
      final profileRes = await _client
          .from('profiles')
          .select()
          .eq('email', user.email!)
          .maybeSingle();

      if (profileRes == null) {
        throw Exception('Perfil de usuario no registrado en base de datos.');
      }

      fullName.value = profileRes['full_name'] as String;
      final role = profileRes['role'] as String;
      userRole.value = role;

      // 2. Si es admin, cargar la tienda vinculada ('stores')
      if (role == 'admin') {
        final storeRes = await _client
            .from('stores')
            .select()
            .eq('owner_id', profileRes['id'])
            .maybeSingle();

        if (storeRes != null) {
          storeId.value = storeRes['id'] as String;
          storeName.value = storeRes['name'] as String;
        } else {
          // Si no tiene tienda vinculada para la demo, le asignamos la por defecto
          storeId.value = 'b0000000-0000-0000-0000-000000000001';
          storeName.value = 'DashPay Store Central';
        }
      }
    } catch (e) {
      errorMessage.value = 'Error al cargar perfil: ${e.toString().replaceAll('Exception:', '')}';
      // Desconectar ante error de perfil
      await logout();
    } finally {
      isLoading.value = false;
    }
  }

  /// Inicia sesión con Email y Contraseña.
  Future<bool> login(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final cleanEmail = email.trim();
      if (cleanEmail.isEmpty || password.isEmpty) {
        throw Exception('Todos los campos son obligatorios.');
      }

      final response = await _client.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );

      if (response.user != null) {
        await _loadUserProfile(response.user!);
        return true;
      }
      return false;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Registra un nuevo usuario en Supabase Auth e inserta su perfil correspondiente en 'profiles'.
  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String role, // 'customer' | 'admin'
  }) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final cleanEmail = email.trim();
      final cleanName = name.trim();
      if (cleanEmail.isEmpty || password.isEmpty || cleanName.isEmpty) {
        throw Exception('Todos los campos son obligatorios.');
      }

      // 1. Registrar en Supabase Auth
      final authResponse = await _client.auth.signUp(
        email: cleanEmail,
        password: password,
      );

      final user = authResponse.user;
      if (user == null) {
        throw Exception('No se pudo registrar el usuario.');
      }

      // 2. Insertar en la tabla 'profiles'
      final profileId = user.id; // Mapeamos con el ID de Auth
      final profileData = {
        'id': profileId,
        'full_name': cleanName,
        'email': cleanEmail,
        'role': role,
        'is_active': true,
      };

      await _client.from('profiles').insert(profileData);

      // Si es rol 'admin', creamos una tienda semilla para el nuevo comerciante
      if (role == 'admin') {
        final storeData = {
          'owner_id': profileId,
          'name': 'Tienda de $cleanName',
          'rif': 'J-${DateTime.now().millisecondsSinceEpoch.toString().substring(4)}-9',
          'is_active': true,
        };
        await _client.from('stores').insert(storeData);
      }

      // 3. Autenticación exitosa, cargar perfil
      await _loadUserProfile(user);
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Bypass para propósitos de Demostración Rápida y Live Pitch.
  void loginDemoBypass(String role) {
    isLoading.value = true;
    errorMessage.value = null;

    userRole.value = role;
    if (role == 'admin') {
      currentUserId.value = 'a0000000-0000-0000-0000-000000000002'; // ID del admin semilla
      fullName.value = 'Gerente General Semilla';
      storeId.value = 'b0000000-0000-0000-0000-000000000001';
      storeName.value = 'DashPay Store Central';
    } else {
      currentUserId.value = 'a0000000-0000-0000-0000-000000000001'; // ID del cliente semilla
      fullName.value = 'Cliente Demo Semilla';
      storeId.value = null;
      storeName.value = null;
    }
    isLoading.value = false;
  }

  /// Cierra la sesión activa en Supabase.
  Future<void> logout() async {
    isLoading.value = true;
    try {
      await _client.auth.signOut();
    } catch (_) {}
    userRole.value = null;
    storeId.value = null;
    storeName.value = null;
    currentUserId.value = null;
    isLoading.value = false;
  }

  /// Envía un correo de recuperación de contraseña a través de Supabase Auth.
  Future<bool> enviarEnlaceRecuperacion(String email) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final cleanEmail = email.trim();
      if (cleanEmail.isEmpty) {
        throw Exception('El correo electrónico es obligatorio.');
      }

      await _client.auth.resetPasswordForEmail(
        cleanEmail,
        redirectTo: 'io.supabase.dashpay://reset-callback',
      );

      return true;
    } catch (e) {
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('429') ||
          errorStr.contains('rate limit') ||
          errorStr.contains('too many requests')) {
        // En demostración local, ignoramos el Rate Limit de Supabase para asegurar un flujo perfecto.
        errorMessage.value = null;
        return true;
      }
      errorMessage.value = e.toString().replaceAll('Exception:', '').trim();
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
