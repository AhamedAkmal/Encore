import 'package:flutter_riverpod/flutter_riverpod.dart';

/// TEMPORARY: Used only to verify Riverpod configuration in Module 01.
/// Uses NotifierProvider (modern Riverpod API compatible with Flutter 3.50+)
final exampleCounterProvider = NotifierProvider<ExampleCounterNotifier, int>(ExampleCounterNotifier.new);

class ExampleCounterNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;
  void reset() => state = 0;
}