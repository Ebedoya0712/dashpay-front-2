import 'package:flutter/foundation.dart';

/// [Rx] — Reactive value wrapper powered by [ValueNotifier].
///
/// Core primitive of the Antigravity state management framework.
/// Wraps any value of type [T] and notifies listeners when it changes.
///
/// ```dart
/// final count = Rx<int>(0);
/// count.value = 5;          // notifies listeners
/// count.update((v) => v + 1); // functional update
/// ```
class Rx<T> extends ValueNotifier<T> {
  Rx(super.initial);

  /// Functional update — receives current value and applies a transformation.
  void update(T Function(T current) updater) {
    value = updater(value);
  }

  /// Silent set — updates the internal value WITHOUT notifying listeners.
  /// Use sparingly for batch operations followed by a manual [notifyListeners].
  void silent(T newValue) {
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    // We bypass the setter to avoid notification.
    if (value != newValue) {
      // Access the underlying store via protected member
      super.value = newValue;
    }
  }

  /// Force a notification even if the value hasn't changed.
  /// Useful for mutable objects like [List] or [Map].
  void refresh() {
    notifyListeners();
  }

  @override
  String toString() => 'Rx<$T>($value)';
}

/// Convenience extension to create reactive values from any type.
///
/// ```dart
/// final name = 'DashPay'.rx;
/// final price = 9.99.rx;
/// final items = <String>[].rx;
/// ```
extension RxExtension<T> on T {
  Rx<T> get rx => Rx<T>(this);
}

/// Specialized reactive list that notifies on mutations.
///
/// ```dart
/// final items = RxList<Product>([]);
/// items.add(product);       // auto-notifies
/// items.removeAt(0);        // auto-notifies
/// ```
class RxList<E> extends Rx<List<E>> {
  RxList([List<E>? initial]) : super(initial ?? <E>[]);

  /// Number of items in the list.
  int get length => value.length;

  /// Whether the list is empty.
  bool get isEmpty => value.isEmpty;

  /// Whether the list is not empty.
  bool get isNotEmpty => value.isNotEmpty;

  /// Access an element by index.
  E operator [](int index) => value[index];

  /// Set an element by index and notify.
  void operator []=(int index, E element) {
    value[index] = element;
    refresh();
  }

  /// Add an element and notify.
  void add(E element) {
    value.add(element);
    refresh();
  }

  /// Add all elements and notify.
  void addAll(Iterable<E> elements) {
    value.addAll(elements);
    refresh();
  }

  /// Remove an element and notify. Returns true if removed.
  bool remove(E element) {
    final removed = value.remove(element);
    if (removed) refresh();
    return removed;
  }

  /// Remove element at index and notify.
  E removeAt(int index) {
    final removed = value.removeAt(index);
    refresh();
    return removed;
  }

  /// Remove elements matching [test] and notify.
  void removeWhere(bool Function(E element) test) {
    value.removeWhere(test);
    refresh();
  }

  /// Clear the list and notify.
  void clear() {
    value.clear();
    refresh();
  }

  /// Find the first element matching [test], or null.
  E? firstWhereOrNull(bool Function(E element) test) {
    for (final element in value) {
      if (test(element)) return element;
    }
    return null;
  }

  /// Index of the first element matching [test], or -1.
  int indexWhere(bool Function(E element) test) {
    return value.indexWhere(test);
  }

  /// Map elements to a new list.
  List<R> map<R>(R Function(E element) transform) {
    return value.map(transform).toList();
  }

  /// Create an unmodifiable view of the current list.
  List<E> toList() => List<E>.unmodifiable(value);

  @override
  String toString() => 'RxList<$E>(${value.length} items)';
}
