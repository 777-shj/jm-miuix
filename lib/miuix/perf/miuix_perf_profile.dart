// Optional performance profile for the Snapdragon 8 Gen 2 build.
//
// Enabled only with `--dart-define=SD8GEN2_PROFILE=true`; the default build is
// byte-for-byte unaffected. This tunes Flutter's own image cache capacity for
// a 12GB-class device and does not replace any of JMComic3's four cache layers.
import 'package:flutter/widgets.dart';

const bool kSd8Gen2Profile = bool.fromEnvironment('SD8GEN2_PROFILE');

class MiuixPerfProfile {
  const MiuixPerfProfile._();

  static void apply() {
    if (!kSd8Gen2Profile) return;
    final cache = PaintingBinding.instance.imageCache;
    // Default Flutter cache is 1000 entries / 100 MiB. A Snapdragon 8 Gen 2
    // device has enough RAM to keep more decoded cover/page textures warm.
    cache.maximumSize = 800;
    cache.maximumSizeBytes = 192 << 20; // 192 MiB
  }
}
