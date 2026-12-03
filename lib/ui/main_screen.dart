import 'package:material_ui/material_ui.dart';

import '../data/textos.dart';
import 'home_screen.dart';
import 'music_controller.dart';
import 'my_steps_screen.dart';
import 'notification_controller.dart';
import 'step_controller.dart';

/// Las dos pestañas, el juego y "Mis pasos", y el botón de la portada.
class MainScreen extends StatefulWidget {
  const MainScreen({
    super.key,
    required this.controller,
    this.music,
    this.notifications,
    this.onTitle,
    this.onReset,
  });

  final StepController controller;
  final MusicController? music;
  final NotificationController? notifications;

  /// Volver a la portada (no es una pestaña).
  final VoidCallback? onTitle;

  /// Después de reiniciar el juego desde "Mis pasos".
  final VoidCallback? onReset;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack: el juego sigue vivo (avisos en cola) al cambiar de
      // pestaña.
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(controller: widget.controller, music: widget.music),
          MyStepsScreen(
            controller: widget.controller,
            music: widget.music,
            notifications: widget.notifications,
            onReset: widget.onReset,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) {
          if (i == _titleIndex) {
            widget.onTitle?.call();
          } else {
            setState(() => _tab = i);
          }
        },
        destinations: [
          ..._tabs,
          if (widget.onTitle != null)
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: Strings.tabTitle,
            ),
        ],
      ),
    );
  }

  static const _titleIndex = 2;

  static const _tabs = [
    NavigationDestination(
      icon: Icon(Icons.map_outlined),
      selectedIcon: Icon(Icons.map),
      label: Strings.tabGame,
    ),
    NavigationDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: Strings.tabSteps,
    ),
  ];
}
