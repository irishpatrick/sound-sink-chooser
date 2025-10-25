import 'package:flutter/material.dart';
import 'package:mixer/device_entry.dart';
import 'package:mixer/instance_mutex.dart';
import 'package:mixer/volume_slider.dart';
import 'wpctl.dart';
import 'primary_button.dart';

class DeviceList extends StatefulWidget {
  const DeviceList({super.key});

  @override
  State<StatefulWidget> createState() => _DeviceListState();
}

class _DeviceListState extends State<DeviceList> {
  late Future<List<Device>> devices;

  @override
  void initState() {
    devices = WpCtl.getSinks();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: devices,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          var devs = snapshot.data!;
          var curDev = Device.findActiveDevice(devs)!;

          return Container(
            padding: EdgeInsets.all(24),
            width: 640,
            height: 480,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.fromLTRB(0, 20, 0, 20),
                      child: PrimaryButton(
                        text: "Done",
                        onClick: () => InstanceMutex.quit(0),
                      ),
                    ),
                    Container(padding: EdgeInsets.fromLTRB(40, 0, 0, 0)),
                    VolumeSlider(device: curDev),
                  ],
                ),
                Expanded(
                  child: ListView(
                    children: devs
                        .map(
                          (dev) => Container(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: DeviceEntry(
                              device: dev,
                              onClick: () {
                                WpCtl.setSink(dev.id)
                                    .then((e) {
                                      devices = WpCtl.getSinks();
                                      setState(() {});
                                    })
                                    .onError<ExecNotFoundException>((e, s) {
                                      if (context.mounted) {
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) =>
                                              AlertDialog(
                                                title: const Text(
                                                  'Fatal Error.',
                                                ),
                                                content: Text(
                                                  '${e.execName} was not found on the system!',
                                                ),
                                              ),
                                        );
                                      }
                                    })
                                    .onError<ExternalToolException>((e, s) {
                                      if (context.mounted) {
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) =>
                                              AlertDialog(
                                                title: const Text(
                                                  'Fatal Error.',
                                                ),
                                                content: Text(
                                                  'wpctl error: ${e.reason}',
                                                ),
                                              ),
                                        );
                                      }
                                    });
                              },
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          );
        } else {
          return CircularProgressIndicator();
        }
      },
    );
  }
}
