import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'cnpj_screen.dart';

void main() => runApp(
      DevicePreview(
        enabled: true,
        builder: (context) => const MeuApp(),
      ),
    );

class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      home: const CnpjScreen(),
    );
  }
}
