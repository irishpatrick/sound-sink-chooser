import 'dart:io';

class ExecNotFoundException implements Exception {
  String execName;
  ExecNotFoundException(this.execName);
}

class ExternalToolException implements Exception {
  String reason;
  ExternalToolException(this.reason);
}

class Device {
  final String id;
  final String name;
  final bool active;
  final double volume;

  const Device({
    required this.id,
    required this.name,
    this.active = false,
    this.volume = 0.0,
  });

  factory Device.parseEntry(String entry) {
    var isActive = entry.startsWith(RegExp(r'\s*│\s+\*\s*[0-9]+\.'));
    var start = entry.indexOf(RegExp(r'[0-9]+\.'));
    var id = entry.substring(start, entry.indexOf('.'));
    var name = entry
        .substring(entry.indexOf('.') + 1, entry.indexOf('[vol:') - 1)
        .trim();

    var params = entry.substring(entry.indexOf('[vol:'));
    var volFrac = params.substring(5, params.length - 1);
    var vol = double.parse(volFrac);
    return Device(id: id, name: name, active: isActive, volume: vol);
  }

  @override
  String toString() {
    return 'Device(id: "$id", name: "$name", active: "$active", volume: $volume)';
  }

  static Device? findActiveDevice(List<Device> devices) {
    var active = devices.reduce((v, e) {
      if (v.active) {
        return v;
      }

      if (e.active) {
        return e;
      }

      return v;
    });

    if (active.active) {
      return active;
    }

    return null;
  }
}

class WpCtl {
  static Future<List<Device>> getSinks() async {
    try {
      var result = await Process.run('wpctl', ['status']);
      if (result.exitCode != 0) {
        throw ExternalToolException('wpctl exited with ${result.exitCode}');
      }

      String out = result.stdout;

      var start = out.indexOf(RegExp(r'\s+├─ Sinks:'));
      var end = out.indexOf(RegExp(r'\s+├─ Sources:'));
      var section = out.substring(start, end);
      var lines = section.split('\n');
      var devices = lines.sublist(2, lines.length - 1);

      return devices.map(Device.parseEntry).toList();
    } on ProcessException catch (e, _) {
      throw ExecNotFoundException('wpctl');
    }
  }

  static Future<void> setSink(String id) async {
    try {
      var result = await Process.run('wpctl', ['set-default', id]);
      if (result.exitCode != 0) {
        throw ExternalToolException('wpctl exited with ${result.exitCode}');
      }
    } on ProcessException catch (e, _) {
      throw ExecNotFoundException('wpctl');
    }
  }

  static Future<void> setSinkVolume(String id, double volume) async {
    try {
      var result = await Process.run('wpctl', [
        'set-volume',
        id,
        volume.toString(),
      ]);
      if (result.exitCode != 0) {
        throw ExternalToolException('wpctl exited with ${result.exitCode}');
      }
    } on ProcessException catch (e, _) {
      throw ExecNotFoundException('wpctl');
    }
  }
}
