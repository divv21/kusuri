import 'package:flutter/material.dart';
import 'package:kusuri/repositories/local_medicine_repository.dart';
import 'package:kusuri/services/reminder_service.dart';
import 'package:kusuri/services/scan_service.dart';
import 'package:kusuri/services/suggestion_service.dart';
import 'package:kusuri/utils/theme/kusuri_theme.dart';
import 'package:kusuri/viewmodels/add_medicine_viewmodel.dart';
import 'package:kusuri/viewmodels/medicine_viewmodel.dart';
import 'package:kusuri/views/home_screen.dart';
import 'package:provider/provider.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initNotifications();
  final suggestionService = SuggestionService();
  await suggestionService.loadSuggestions();

  runApp(KusuriApp(suggestionService: suggestionService));
}

class KusuriApp extends StatelessWidget {
  final SuggestionService suggestionService;

  const KusuriApp({super.key, required this.suggestionService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MedicineViewModel(
            repository: LocalMedicineRepository(),
          )..loadMedicines(),
        ),
        ChangeNotifierProvider(
          create: (_) => AddMedicineViewModel(
            suggestionService: suggestionService,
            scanService: ScanService(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Kusuri',
        theme: KusuriTheme.lightTheme,
        home: HomeScreen(),
      ),
    );
  }
}
