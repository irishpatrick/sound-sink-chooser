import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mixer/device_list.dart';
import 'package:mixer/instance_mutex.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions windowOpts = WindowOptions(
    alwaysOnTop: true,
    skipTaskbar: true,
    center: false,
    title: "Output Chooser",
  );

  windowManager.waitUntilReadyToShow(windowOpts, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple, brightness: .dark),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<StatefulWidget> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with WindowListener {
  @override
  void initState() {
    windowManager.addListener(this);
    if (kReleaseMode) {
      if (!InstanceMutex.lock()) {
        print('instance already running, exiting.');
        exit(0);
      }
    }
    super.initState();
  }

  @override
  void dispose() {
    InstanceMutex.unlock();
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowClose() {
    InstanceMutex.unlock();
    super.onWindowClose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: Column(mainAxisAlignment: .center, children: [DeviceList()]),
      ),
    );
  }
}
