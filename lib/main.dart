import 'package:flutter/material.dart';
import 'screens/main_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appState = AppState();
  await appState.init();

  runApp(TorqueApp(appState: appState));
}

class TorqueApp extends StatefulWidget {
  final AppState appState;

  const TorqueApp({super.key, required this.appState});

  @override
  State<TorqueApp> createState() => _TorqueAppState();
}

class _TorqueAppState extends State<TorqueApp> {
  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onStateChange);
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateChange);
    super.dispose();
  }

  void _onStateChange() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Torque',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: MainShell(state: widget.appState),
    );
  }
}
