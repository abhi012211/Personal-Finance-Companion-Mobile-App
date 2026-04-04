import 'package:hooks_riverpod/hooks_riverpod.dart';

class NavigationNotifier extends Notifier<int> {
  // Navigation history stack
  final List<int> _history = [];

  @override
  int build() {
    return 0; // Default to Home tab
  }

  /// Whether the navigation can pop back into history
  bool get canPop => _history.isNotEmpty || state != 0;

  /// Change the current tab and record history
  void setIndex(int index) {
    if (state == index) return;
    
    // Maintain a history of visited tabs
    // If the index is already in history, move it to the end (most recent)
    _history.remove(state);
    _history.add(state);
    
    state = index;
  }

  /// Go back to the previous tab in history
  /// Returns [true] if navigated back, [false] if already at the root
  bool goBack() {
    if (_history.isEmpty) {
      if (state != 0) {
        state = 0;
        return true;
      }
      return false; // No more history, allow app exit
    }
    
    // Pop the last visited index
    final lastIndex = _history.removeLast();
    state = lastIndex;
    return true;
  }
}

final navigationProvider = NotifierProvider<NavigationNotifier, int>(NavigationNotifier.new);

// Keep the old provider name if possible or update all references
// To avoid breaking changes, I'll use navigationProvider as the new standard
