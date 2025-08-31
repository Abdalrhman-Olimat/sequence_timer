import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/timer_service.dart';
import 'models/app_settings.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SequenceTimerApp());
}

class SequenceTimerApp extends StatelessWidget {
  const SequenceTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => TimerService()),
        ChangeNotifierProvider(create: (context) => AppSettings()),
      ],
      child: MaterialApp(
        title: 'Sequence Timer',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
