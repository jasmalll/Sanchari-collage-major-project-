import 'package:material_ui/material_ui.dart';

class SanchariDestination {
  const SanchariDestination({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class SanchariResponsiveScaffold extends StatefulWidget {
  const SanchariResponsiveScaffold({super.key, required this.destinations, required this.selectedIndex, required this.onSelected, required this.body, this.title, this.actions});

  static const double breakpoint = 768;

  final List<SanchariDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;
  final String? title;
  final List<Widget>? actions;

  @override
  State<SanchariResponsiveScaffold> createState() => _ScaffoldState();
}

class _ScaffoldState extends State<SanchariResponsiveScaffold> {
  bool _extended = true;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= SanchariResponsiveScaffold.breakpoint;
    return Scaffold(
      appBar: AppBar(title: widget.title == null ? null : Text(widget.title!), actions: widget.actions),
      body: SafeArea(
        child: Row(children: [
          if (wide) ...[
            NavigationRail(
              extended: _extended,
              selectedIndex: widget.selectedIndex,
              onDestinationSelected: widget.onSelected,
              leading: IconButton(
                tooltip: _extended ? 'Collapse sidebar' : 'Expand sidebar',
                icon: const Icon(Icons.menu),
                onPressed: () => setState(() => _extended = !_extended),
              ),
              destinations: [
                for (final d in widget.destinations) NavigationRailDestination(icon: Icon(d.icon, semanticLabel: d.label), label: Text(d.label)),
              ],
            ),
            const VerticalDivider(width: 1),
          ],
          Expanded(key: const ValueKey('body'), child: widget.body),
        ]),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: widget.selectedIndex,
              onDestinationSelected: widget.onSelected,
              destinations: [
                for (final d in widget.destinations) NavigationDestination(icon: Icon(d.icon), label: d.label),
              ],
            ),
    );
  }
}
