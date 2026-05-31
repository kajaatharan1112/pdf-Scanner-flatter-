import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'storage_service.dart';

class ThemeNotifier extends Notifier<bool> {
  @override
  bool build() => StorageService.instance.isDarkMode;

  Future<void> toggle() async {
    state = !state;
    await StorageService.instance.setDarkMode(state);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, bool>(ThemeNotifier.new);
