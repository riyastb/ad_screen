import 'package:advertisment_screen/advertise/models/branch_theme.dart';
import 'package:advertisment_screen/core/responsive/responsive_helper.dart';
import 'package:advertisment_screen/domain/branch/model/branch.dart';
import 'package:flutter/material.dart';

class OfferDescriptionBanner extends StatelessWidget {
  final List<Branch>? branches;
  final BranchTheme theme;

  const OfferDescriptionBanner({
    super.key,
    this.branches,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Container(
      height: responsive.getHeight(responsive.isLandscape ? 0.18 : 0.12),
      decoration: BoxDecoration(
        color: const Color(0xFF001128),
        borderRadius: BorderRadius.circular(responsive.getBorderRadius(14)),
        border: Border.all(color: const Color(0xFFFF7900), width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/lari_banner.png',
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          Positioned(
            left: responsive.getPadding(10),
            top: 0,
            bottom: 0,
            child: Icon(
              Icons.chevron_left,
              color: const Color(0xFFFF7900),
              size: responsive.getIconSize(44),
            ),
          ),
          Positioned(
            right: responsive.getPadding(10),
            top: 0,
            bottom: 0,
            child: Icon(
              Icons.chevron_right,
              color: const Color(0xFFFF7900),
              size: responsive.getIconSize(44),
            ),
          ),
          Positioned(
            bottom: responsive.getPadding(4),
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                _PagerDot(active: true),
                _PagerDot(active: false),
                _PagerDot(active: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PagerDot extends StatelessWidget {
  final bool active;

  const _PagerDot({required this.active});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: active ? 10 : 8,
      height: active ? 10 : 8,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? const Color(0xFFFF7900) : Colors.white,
      ),
    );
  }
}
