import 'package:advertisment_screen/advertise/models/branch_theme.dart';
import 'package:advertisment_screen/core/responsive/responsive_helper.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CurrencyBillboardTileWidget extends StatelessWidget {
  final String? currencyCode;
  final String? countryCode;
  final String? countryName;
  final String? currencyName;
  final double? buyRate;
  final double? sellRate;
  final double? remittanceRate;
  final String baseCurrencyCode;
  final BranchTheme theme;
  final double? height;

  const CurrencyBillboardTileWidget({
    super.key,
    required this.currencyCode,
    this.countryCode,
    this.countryName,
    this.currencyName,
    required this.buyRate,
    required this.sellRate,
    this.remittanceRate,
    this.baseCurrencyCode = 'AED',
    required this.theme,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final fontSize = responsive.getFontSize(responsive.width * 0.012);

    return Container(
      height: height,
      color: Colors.white,
      child: Row(
        children: [
          Expanded(child: _currencyCell(context, fontSize)),
          _GridDivider(),
          Expanded(child: _rateCell(context, buyRate, fontSize)),
          _GridDivider(),
          Expanded(child: _rateCell(context, sellRate, fontSize)),
          _GridDivider(),
          Expanded(child: _remittanceCell(context, fontSize)),
        ],
      ),
    );
  }

  Widget _currencyCell(BuildContext context, double fontSize) {
    final responsive = context.responsive;
    final country = _countryLabel();
    final currency = currencyName?.trim().isNotEmpty == true ? currencyName!.trim() : currencyCode ?? '';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: responsive.getPadding(18)),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE1E4EA), width: 1),
        ),
      ),
      child: Row(
        children: [
          _Flag(countryCode: countryCode),
          SizedBox(width: responsive.getSpacing(14)),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  country,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF07143A),
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                Text(
                  currency,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF07143A),
                    fontSize: fontSize * 0.72,
                    fontWeight: FontWeight.w500,
                    height: 1.05,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: responsive.getSpacing(10)),
          Text(
            currencyCode ?? '-',
            style: GoogleFonts.poppins(
              color: const Color(0xFF07143A),
              fontSize: fontSize * 0.78,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rateCell(BuildContext context, double? value, double fontSize) {
    if (value == null || value <= 0) {
      return _emptyCell(fontSize);
    }

    final reciprocal = value == 0 ? null : 1 / value;
    return _GridCell(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _RateValue(value: value, fontSize: fontSize * 1.35),
          if (reciprocal != null)
            Text(
              'Recip. ${reciprocal.toStringAsFixed(4)}',
              style: GoogleFonts.poppins(
                color: const Color(0xFF07143A),
                fontSize: fontSize * 0.68,
                fontWeight: FontWeight.w500,
                height: 1,
              ),
            ),
        ],
      ),
    );
  }

  Widget _remittanceCell(BuildContext context, double fontSize) {
    final value = remittanceRate;
    if (value == null || value <= 0) {
      return _emptyCell(fontSize);
    }

    return _GridCell(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _RateValue(value: value, fontSize: fontSize * 1.25),
          Text(
            'Recip. ${(1 / value).toStringAsFixed(4)}',
            style: GoogleFonts.poppins(
              color: const Color(0xFF07143A),
              fontSize: fontSize * 0.66,
              fontWeight: FontWeight.w500,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyCell(double fontSize) {
    return _GridCell(
      child: Text(
        '-',
        style: GoogleFonts.poppins(
          color: const Color(0xFF07143A),
          fontSize: fontSize * 1.1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  String _countryLabel() {
    if (countryName?.trim().isNotEmpty == true) {
      return countryName!.trim();
    }
    return currencyCode ?? '-';
  }
}

class _RateValue extends StatelessWidget {
  final double value;
  final double fontSize;

  const _RateValue({required this.value, required this.fontSize});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value >= 10 ? value.toStringAsFixed(2) : value.toStringAsFixed(4),
            style: GoogleFonts.poppins(
              color: const Color(0xFF07143A),
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          SizedBox(width: context.responsive.getSpacing(8)),
          Icon(
            Icons.arrow_drop_up,
            color: const Color(0xFF009846),
            size: fontSize * 1.2,
          ),
        ],
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  final String? countryCode;

  const _Flag({required this.countryCode});

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final code = countryCode?.toLowerCase().trim();
    return SizedBox(
      width: responsive.getWidth(0.045),
      height: responsive.getHeight(0.022),
      child: code == null || code.isEmpty
          ? const Icon(Icons.flag_outlined, color: Color(0xFF07143A))
          : Image.asset(
              'icons/flags/png100px/$code.png',
              package: 'country_icons',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.flag_outlined, color: Color(0xFF07143A));
              },
            ),
    );
  }
}

class _GridCell extends StatelessWidget {
  final Widget child;

  const _GridCell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE1E4EA), width: 1),
        ),
      ),
      child: child,
    );
  }
}

class _GridDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, color: const Color(0xFFE1E4EA));
  }
}
