import 'package:material_ui/material_ui.dart';

class MocVideoPage extends StatefulWidget {
  const MocVideoPage({super.key});

  @override
  State<MocVideoPage> createState() => _MocVideoPageState();
}

class _MocVideoPageState extends State<MocVideoPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Videos')),
      body: Center(child: Text("Videos Page")),
    );
  }
}
