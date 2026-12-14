/// Walton TV IR command table.
/// Protocol: 38 kHz NEC-style, frame = 0x00 0xBC CMD ~CMD, sent LSB first.

String hexByte(int v) =>
    '0x${v.toRadixString(16).padLeft(2, '0').toUpperCase()}';

/// 32-bit frame as hex text, e.g. Power -> 00BC00FF.
String irFrameHex(int cmd) {
  String b(int v) => v.toRadixString(16).padLeft(2, '0').toUpperCase();
  return '00BC${b(cmd)}${b(0xFF - cmd)}';
}

class RemoteCommand {
  final String id;
  final String label;
  final int cmd;
  const RemoteCommand(this.id, this.label, this.cmd);

  String get hex => hexByte(cmd);
  String get frame => irFrameHex(cmd);
}

class WaltonCommands {
  WaltonCommands._();

  // Power / audio
  static const power = RemoteCommand('power', 'Power', 0x00);
  static const mute = RemoteCommand('mute', 'Mute', 0x01);
  static const volUp = RemoteCommand('vol_up', 'VOL +', 0x48);
  static const volDown = RemoteCommand('vol_down', 'VOL -', 0x49);
  static const chUp = RemoteCommand('ch_up', 'CH +', 0x4A);
  static const chDown = RemoteCommand('ch_down', 'CH -', 0x4B);

  // Picture / sound / misc
  static const picture = RemoteCommand('picture', 'Picture', 0x02);
  static const sound = RemoteCommand('sound', 'Sound', 0x03);
  static const subtitle = RemoteCommand('subtitle', 'Subtitle', 0x75);
  static const sleep = RemoteCommand('sleep', 'Sleep', 0x5B);
  static const display = RemoteCommand('display', 'Display', 0x16);

  // Digits
  static const num1 = RemoteCommand('1', '1', 0x05);
  static const num2 = RemoteCommand('2', '2', 0x06);
  static const num3 = RemoteCommand('3', '3', 0x07);
  static const num4 = RemoteCommand('4', '4', 0x08);
  static const num5 = RemoteCommand('5', '5', 0x09);
  static const num6 = RemoteCommand('6', '6', 0x0A);
  static const num7 = RemoteCommand('7', '7', 0x0B);
  static const num8 = RemoteCommand('8', '8', 0x0C);
  static const num9 = RemoteCommand('9', '9', 0x0D);
  static const num0 = RemoteCommand('0', '0', 0x42);

  // Navigation
  static const ok = RemoteCommand('ok', 'OK', 0x10);
  static const left = RemoteCommand('left', 'Left', 0x11);
  static const right = RemoteCommand('right', 'Right', 0x12);
  static const up = RemoteCommand('up', 'Up', 0x13);
  static const down = RemoteCommand('down', 'Down', 0x14);
  static const menu = RemoteCommand('menu', 'Menu', 0x40);
  static const exit = RemoteCommand('exit', 'Exit', 0x47);
  static const recallBack = RemoteCommand('recall_back', 'Back / Recall', 0x44);
  static const home = RemoteCommand('home', 'Home', 0x45);

  // Inputs
  static const source = RemoteCommand('source', 'Source', 0x43);
  static const hdmi = RemoteCommand('hdmi', 'HDMI', 0x7B);
  static const av = RemoteCommand('av', 'AV', 0x7C);
  static const vga = RemoteCommand('vga', 'VGA', 0x7F);

  // Media
  static const playPause = RemoteCommand('play_pause', 'Play / Pause', 0x52);
  static const rewind = RemoteCommand('rewind', 'Rewind', 0x54);
  static const forward = RemoteCommand('forward', 'Forward', 0x55);
  static const next = RemoteCommand('next', 'Next', 0x58);
  static const fileManager = RemoteCommand('file_manager', 'File Manager', 0x74);
  static const fileManagerAlt =
      RemoteCommand('file_manager_alt', 'File Manager (Alt)', 0x7A);

  // Apps / TV-side screens. YouTube and TV Settings are IR codes for the TV,
  // they never open anything on the phone.
  static const netflix = RemoteCommand('netflix', 'Netflix', 0x50);
  static const youtube = RemoteCommand('youtube', 'YouTube', 0x60);
  static const youtubeBack = RemoteCommand('youtube_back', 'YouTube Back', 0x62);
  static const videoRestart = RemoteCommand('video_restart', 'Video Restart', 0x63);
  static const mousePointer = RemoteCommand('mouse_pointer', 'Mouse Pointer', 0x6A);
  static const tvSettings = RemoteCommand('tv_settings', 'TV Settings', 0x90);
  static const eShare = RemoteCommand('eshare', 'e-Share', 0x9A);

  /// Codes the TV does not use by default. Safe targets for custom buttons.
  static const List<int> freeCodes = [0x15, 0x41, 0x57, 0x5A, 0x5C, 0x5D, 0x5E];

  /// Everything above, for the command picker.
  static const List<RemoteCommand> all = [
    power, mute, volUp, volDown, chUp, chDown,
    picture, sound, subtitle, sleep, display,
    num1, num2, num3, num4, num5, num6, num7, num8, num9, num0,
    ok, left, right, up, down, menu, exit, recallBack, home,
    source, hdmi, av, vga,
    playPause, rewind, forward, next, fileManager, fileManagerAlt,
    netflix, youtube, youtubeBack, videoRestart, mousePointer, tvSettings, eShare,
  ];
}
