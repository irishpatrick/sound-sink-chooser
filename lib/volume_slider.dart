import 'package:flutter/material.dart';
import 'wpctl.dart';

class VolumeSlider extends StatefulWidget {
  final Device device;

  const VolumeSlider({super.key, required this.device});

  @override
  State<StatefulWidget> createState() => _VolumeSliderState();
}

class _VolumeSliderState extends State<VolumeSlider> {
  double volume = 0;
  Device? curDev;

  @override
  Widget build(BuildContext context) {
    if (widget.device != curDev) {
      curDev = widget.device;
      volume = curDev!.volume * 100;
    }

    return Row(
      children: [
        Icon(Icons.volume_up),
        Container(
          padding: EdgeInsets.fromLTRB(0, 20, 20, 20),
          child: Slider(
            onChanged: (v) {
              WpCtl.setSinkVolume(widget.device.id, volume / 100.0).then((_) {
                setState(() {
                  volume = v;
                });
              });
            },
            onChangeEnd: (v) {
              WpCtl.setSinkVolume(widget.device.id, volume / 100.0).then((_) {
                setState(() {
                  volume = v;
                });
              });
            },
            min: 0,
            max: 100,
            value: volume,
          ),
        ),
      ],
    );
  }
}
