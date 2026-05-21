import 'package:flutter/widgets.dart';
import 'reactive_value.dart';

/// [RxBuilder] — Rebuilds its child whenever an [Rx] value changes.
///
/// The simplest way to bind a reactive value to the UI.
///
/// ```dart
/// RxBuilder(
///   reactive: cartController.total,
///   builder: (context, total) => Text('\$$total'),
/// )
/// ```
class RxBuilder<T> extends StatelessWidget {
  /// The reactive value to observe.
  final Rx<T> reactive;

  /// Builder function that receives the current value.
  final Widget Function(BuildContext context, T value) builder;

  const RxBuilder({
    super.key,
    required this.reactive,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<T>(
      valueListenable: reactive,
      builder: (context, value, _) => builder(context, value),
    );
  }
}

/// [RxMultiBuilder2] — Rebuilds when ANY of two reactive values change.
///
/// ```dart
/// RxMultiBuilder2(
///   rx1: controller.items,
///   rx2: controller.total,
///   builder: (context, items, total) => ...,
/// )
/// ```
class RxMultiBuilder2<A, B> extends StatelessWidget {
  final Rx<A> rx1;
  final Rx<B> rx2;
  final Widget Function(BuildContext context, A a, B b) builder;

  const RxMultiBuilder2({
    super.key,
    required this.rx1,
    required this.rx2,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<A>(
      valueListenable: rx1,
      builder: (context, a, _) => ValueListenableBuilder<B>(
        valueListenable: rx2,
        builder: (context, b, _) => builder(context, a, b),
      ),
    );
  }
}

/// [RxMultiBuilder3] — Rebuilds when ANY of three reactive values change.
class RxMultiBuilder3<A, B, C> extends StatelessWidget {
  final Rx<A> rx1;
  final Rx<B> rx2;
  final Rx<C> rx3;
  final Widget Function(BuildContext context, A a, B b, C c) builder;

  const RxMultiBuilder3({
    super.key,
    required this.rx1,
    required this.rx2,
    required this.rx3,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<A>(
      valueListenable: rx1,
      builder: (context, a, _) => ValueListenableBuilder<B>(
        valueListenable: rx2,
        builder: (context, b, _) => ValueListenableBuilder<C>(
          valueListenable: rx3,
          builder: (context, c, _) => builder(context, a, b, c),
        ),
      ),
    );
  }
}
