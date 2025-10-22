import 'package:flutter/material.dart';
import 'wpctl.dart';

class DeviceEntry extends StatelessWidget {
  final Device device;
  final VoidCallback? onClick;

  const DeviceEntry({super.key, required this.device, this.onClick});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClick,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          color: device.active
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : Theme.of(context).colorScheme.surfaceContainer,
        ),
        child: Container(
          padding: EdgeInsets.all(18),
          child: Row(
            mainAxisAlignment: .start,
            children: [Text(device.name, style: TextStyle(fontSize: 18))],
          ),
        ),
      ),
    );
  }
}
