import 'dart:io';

class InstanceMutex {
  static final lockname = '/tmp/myswaymixerlock';
  static bool lock() {
    var lockfile = File(lockname);
    if (lockfile.existsSync() &&
        DateTime.now().difference(lockfile.lastModifiedSync()).inMinutes < 5) {
      return false;
    }

    lockfile.writeAsStringSync('lock', flush: true);

    return true;
  }

  static void unlock() {
    var lockfile = File(lockname);
    try {
      lockfile.deleteSync();
    } on PathNotFoundException catch (e) {
      print(e);
    }
  }

  static void quit(int code) {
    unlock();
    exit(code);
  }
}
