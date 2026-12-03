import 'package:flutter/material.dart';
import 'generated/penpot/prototype_destinations.dart';
import 'screen_registry.dart';

void main() => runApp(const DesignGallery());

class DesignGallery extends StatelessWidget {
  const DesignGallery({super.key, this.initialScreen = 'home'});
  final String initialScreen;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Baby Buddy · revisão das telas',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      fontFamily: 'Roboto',
      colorSchemeSeed: const Color(0xff245c51),
      scaffoldBackgroundColor: const Color(0xffe3e6dd),
    ),
    home: GalleryPage(initialScreen: initialScreen),
  );
}

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key, required this.initialScreen});
  final String initialScreen;
  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  late String current = widget.initialScreen;
  final history = <String>[];
  double previewWidth = 430;
  void navigate(String route) {
    if (route == current) return;
    setState(() {
      history.add(current);
      current = route;
    });
  }

  void act(PenpotPrototypeInteraction action, {BuildContext? overlayContext}) {
    if (action.action == PenpotPrototypeAction.closeOverlay) {
      if (overlayContext != null) Navigator.of(overlayContext).pop();
      return;
    }
    final route = destinationRoutes[action.destination];
    if (route == null) return;
    if (action.action == PenpotPrototypeAction.openOverlay) {
      showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Fechar menu',
        barrierColor: Colors.black38,
        pageBuilder: (context, _, _) => Align(
          alignment: Alignment.centerLeft,
          child: Material(
            color: const Color(0xfff8f7f2),
            child: SafeArea(
              child: SizedBox(
                width: 330,
                height: double.infinity,
                child: SingleChildScrollView(
                  child: screenFactories[route]!(
                    (next) => act(next, overlayContext: context),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      return;
    }
    if (overlayContext != null) Navigator.of(overlayContext).pop();
    navigate(route);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: history.isEmpty
          ? null
          : IconButton(
              tooltip: 'Voltar na revisão',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => setState(() => current = history.removeLast()),
            ),
      title: const Text('Revisão das telas', style: TextStyle(fontSize: 17)),
      actions: [
        PopupMenuButton<double>(
          tooltip: 'Largura da tela',
          onSelected: (v) => setState(() => previewWidth = v),
          itemBuilder: (_) => [
            for (final width in [320.0, 390.0, 430.0])
              PopupMenuItem(value: width, child: Text('${width.toInt()} px')),
          ],
          icon: const Icon(Icons.width_normal),
        ),
      ],
    ),
    drawer: Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '86 telas, formulários e estados\nDados de demonstração',
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final entry in screenTitles.entries)
                    ListTile(
                      selected: entry.key == current,
                      title: Text(entry.value),
                      subtitle: Text(entry.key),
                      onTap: () {
                        Navigator.pop(context);
                        navigate(entry.key);
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    body: Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text(
            'Protótipo navegável · sem gravação no servidor',
            style: TextStyle(fontSize: 12),
          ),
        ),
        Expanded(
          child: Center(
            child: SizedBox(
              width: previewWidth,
              child: ColoredBox(
                color: const Color(0xfff8f7f2),
                child: SingleChildScrollView(
                  key: ValueKey(current),
                  child: screenFactories[current]!(act),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
