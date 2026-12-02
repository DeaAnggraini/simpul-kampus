import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'router.dart';
import 'tema/tema.dart';
import 'umum/gerak.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiClient();
  final auth = AuthService(api);
  await auth.muat(); // pulihkan sesi bila sudah pernah masuk
  runApp(SimpulApp(router: buatRouter(api, auth)));
}

class SimpulApp extends StatelessWidget {
  const SimpulApp({super.key, required this.router});
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Simpul Kampus',
      debugShowCheckedModeBanner: false,
      theme: buatTema(Brightness.light),
      darkTheme: buatTema(Brightness.dark),
      themeMode: ThemeMode.system,
      locale: const Locale('id'),
      supportedLocales: const [Locale('id'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
      scrollBehavior: const GulirHalus(),
    );
  }
}