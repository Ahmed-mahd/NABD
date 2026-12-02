import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  runApp(
    // ProviderScope stores the state of every Riverpod provider.
    // It must wrap the whole app.
    const ProviderScope(child: NabdApp()),
  );
}