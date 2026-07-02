import 'package:advertisment_screen/advertise/models/branch_theme.dart';
import 'package:advertisment_screen/core/responsive/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TabHearder extends StatelessWidget {
  final BranchTheme theme;

  const TabHearder({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final fontSize = responsive.getFontSize(responsive.width * 0.012);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: responsive.getHeight(0.057),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF001128), Color(0xFF001D3D)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          child: Row(
            children: const [
              _RateGroupHeader(
                icon: Icons.arrow_upward,
                iconColor: Color(0xFF00B74A),
                title: 'FOREX BUY',
                subtitle: 'We Buy Foreign Currency',
              ),
              _VerticalDivider(),
              _RateGroupHeader(
                icon: Icons.arrow_downward,
                iconColor: Color(0xFFFF1632),
                title: 'FOREX SELL',
                subtitle: 'We Sell Foreign Currency',
              ),
              _VerticalDivider(),
              _RateGroupHeader(
                icon: Icons.near_me,
                iconColor: Color(0xFFFF7900),
                title: 'REMITTANCE RATES',
                subtitle: 'You Send - They Receive',
              ),
            ],
          ),
        ),
        Container(
          height: responsive.getHeight(0.033),
          color: const Color(0xFF001D3D),
          child: Row(
            children: [
              _ColumnLabel('CURRENCY', fontSize: fontSize),
              _ColumnLabel('WE BUY', fontSize: fontSize),
              _ColumnLabel('WE SELL', fontSize: fontSize),
              _ColumnLabel('YOU GET', fontSize: fontSize),
            ],
          ),
        ),
      ],
    );
  }
}

class _RateGroupHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _RateGroupHeader({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: responsive.getIconSize(38),
            height: responsive.getIconSize(38),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: iconColor, width: 3),
            ),
            child: Icon(icon, color: iconColor, size: responsive.getIconSize(24)),
          ),
          SizedBox(width: responsive.getSpacing(14)),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: responsive.getFontSize(8.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ColumnLabel extends StatelessWidget {
  final String text;
  final double fontSize;

  const _ColumnLabel(this.text, {required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          border: Border(
            left: BorderSide(color: Colors.white24, width: 0.8),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  const _VerticalDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: EdgeInsets.symmetric(vertical: context.responsive.getPadding(10)),
      color: Colors.white24,
    );
  }
}
