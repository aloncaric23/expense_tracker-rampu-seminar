import 'package:material_ui/material_ui.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(title)));
  }
}
