/// Antigravity — Lightweight reactive state management for Flutter.
///
/// A zero-dependency, production-ready framework built on Flutter's
/// native [ValueNotifier] for maximum performance and simplicity.
///
/// Core concepts:
/// - [Rx] / [RxList]: Reactive state primitives.
/// - [ReactiveController]: Lifecycle-managed controller base class.
/// - [RxBuilder]: Widget that auto-rebuilds on state changes.
/// - [ControllerProvider]: Dependency injection via widget tree.
///
/// ```dart
/// import 'package:billing_app/core/antigravity/antigravity.dart';
/// ```
library;

export 'reactive_value.dart';
export 'reactive_builder.dart';
export 'reactive_controller.dart';
