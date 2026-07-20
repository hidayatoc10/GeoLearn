import 'package:flutter/material.dart';

class MenuCard extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  final Color bgColor;
  final VoidCallback? onTap;

  const MenuCard({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.bgColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    /// RESPONSIVE SIZE
    final cardPadding = screenWidth * 0.04;
    final circleSize = screenWidth * 0.16;
    final imageSize = screenWidth * 0.085;

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: onTap,

      child: Container(
        padding: EdgeInsets.all(cardPadding),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            /// ICON
            Container(
              width: circleSize,
              height: circleSize,

              decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),

              child: Center(
                child: Image.asset(
                  image,
                  width: imageSize,
                  height: imageSize,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            SizedBox(height: screenWidth * 0.04),

            /// TITLE
            Text(
              title,
              textAlign: TextAlign.center,

              maxLines: 2,
              overflow: TextOverflow.ellipsis,

              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: screenWidth * 0.040,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF111827),
              ),
            ),

            SizedBox(height: screenWidth * 0.025),

            /// SUBTITLE
            Text(
              subtitle,
              textAlign: TextAlign.center,

              maxLines: 3,
              overflow: TextOverflow.ellipsis,

              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: screenWidth * 0.030,
                height: 1.5,
                color: const Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
