import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'providers/extraction_provider.dart';
import 'providers/recent_history_provider.dart';
import 'routes/app_routes.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DocExtractApp());
}

class DocExtractApp extends StatelessWidget {
  const DocExtractApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RecentHistoryProvider()),
        ChangeNotifierProvider(create: (_) => ExtractionProvider()),
      ],
      child: MaterialApp(
        title: 'DocExtract AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.home,
        routes: AppRoutes.routes,
      ),
    );
  }
}
