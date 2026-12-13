import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/storage.dart';
import 'data/store.dart';
import 'firebase_options.dart';
import 'router.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on UnsupportedError {
    // Non-web platforms are not configured yet; run `flutterfire configure`.
  }

  final storage = await openStorage();
  final store = Store(storage);
  await store.load();

  runApp(FptApp(store: store, router: buildRouter(store)));
}

class FptApp extends StatelessWidget {
  const FptApp({super.key, required this.store, required this.router});

  final Store store;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<Store>.value(
      value: store,
      child: MaterialApp.router(
        title: 'FPT Telecom Tuy Hòa',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        routerConfig: router,
      ),
    );
  }
}
