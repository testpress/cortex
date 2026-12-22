import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Bell icon with a small horizontal line beneath it, matching the Brilliant
/// Pala Announcement drawer icon.
class BPElearnAnnouncementIcon extends StatelessWidget {
  const BPElearnAnnouncementIcon({
    super.key,
    required this.color,
    this.size = 20,
  });

  final Color color;
  final double size;

  static const String _bellSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
  <path d="M18,8a6,6 0,0 0,-12,0c0,7 -3,7 -3,9h18c0,-2 -3,-2 -3,-9"/>
  <path d="M10,21h4"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      _bellSvg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
