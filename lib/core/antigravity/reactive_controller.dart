import 'package:flutter/widgets.dart';
import 'reactive_value.dart';

/// [ReactiveController] — Base class for all Antigravity controllers.
///
/// Provides lifecycle management and automatic disposal of [Rx] values.
/// Extend this class to create feature-specific controllers.
///
/// ```dart
/// class CartController extends ReactiveController {
///   final items = RxList<CartItem>();
///   final total = Rx<double>(0.0);
///
///   @override
///   void onInit() { /* fetch initial data */ }
///
///   @override
///   void onDispose() { /* cleanup */ }
///
///   @override
///   List<Rx> get reactives => [items, total];
/// }
/// ```
abstract class ReactiveController {
  bool _initialized = false;

  /// Whether this controller has been initialized.
  bool get isInitialized => _initialized;

  /// Called once when the controller is first created.
  /// Override to perform setup logic (API calls, subscriptions, etc.)
  void onInit() {}

  /// Called when the controller is being disposed.
  /// Override to perform cleanup (cancel streams, close connections, etc.)
  void onDispose() {}

  /// Return all [Rx] values managed by this controller.
  /// They will be automatically disposed when the controller is disposed.
  List<Rx> get reactives => [];

  /// Initializes the controller. Called automatically by [ControllerProvider].
  void initialize() {
    if (!_initialized) {
      _initialized = true;
      onInit();
    }
  }

  /// Disposes all reactive values and calls [onDispose].
  void dispose() {
    onDispose();
    for (final rx in reactives) {
      rx.dispose();
    }
  }
}

/// [ControllerProvider] — InheritedWidget that provides a controller to the subtree.
///
/// Manages the lifecycle of a [ReactiveController]:
/// - Creates and initializes on mount.
/// - Disposes automatically on unmount.
///
/// ```dart
/// ControllerProvider<CartController>(
///   create: () => CartController(),
///   child: CartView(),
/// )
/// ```
class ControllerProvider<T extends ReactiveController> extends StatefulWidget {
  final T Function() create;
  final Widget child;

  const ControllerProvider({
    super.key,
    required this.create,
    required this.child,
  });

  /// Retrieve the nearest [T] controller from the widget tree.
  static T of<T extends ReactiveController>(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<_ControllerInherited<T>>();
    assert(provider != null, 'No ControllerProvider<$T> found in context');
    return provider!.controller;
  }

  @override
  State<ControllerProvider<T>> createState() => _ControllerProviderState<T>();
}

class _ControllerProviderState<T extends ReactiveController>
    extends State<ControllerProvider<T>> {
  late final T _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.create();
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _ControllerInherited<T>(
      controller: _controller,
      child: widget.child,
    );
  }
}

class _ControllerInherited<T extends ReactiveController>
    extends InheritedWidget {
  final T controller;

  const _ControllerInherited({
    required this.controller,
    required super.child,
  });

  @override
  bool updateShouldNotify(_ControllerInherited<T> oldWidget) => false;
}
