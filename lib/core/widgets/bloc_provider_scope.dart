import 'package:flutter/widgets.dart';

typedef BlocProviderWrapper = Widget Function(Widget child);

/// Flat composition helper folding a list of BlocProvider builders into a nested tree.
class MultiBlocProviderScope extends StatelessWidget {
  final List<BlocProviderWrapper> providers;
  final Widget child;

  const MultiBlocProviderScope({
    super.key,
    required this.providers,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    Widget current = child;
    for (final wrap in providers.reversed) {
      current = wrap(current);
    }
    return current;
  }
}
