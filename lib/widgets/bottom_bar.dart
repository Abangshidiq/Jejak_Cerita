import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatelessWidget {

  final int currentIndex;

  final Function(int) onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return Directionality(

      // =========================
      // FORCE LTR
      // SO ARABIC WON'T FLIP
      // =========================
      textDirection: TextDirection.ltr,

      child: Container(
        padding:
            const EdgeInsets.symmetric(
          vertical: 10,
          horizontal: 6,
        ),

        decoration:
            BoxDecoration(
          color:
              const Color(
            0xFFFDF9FF,
          ),

          boxShadow: [

            BoxShadow(
              color:
                  Colors.black.withOpacity(
                0.05,
              ),

              blurRadius: 6,

              offset:
                  const Offset(
                0,
                -2,
              ),
            ),
          ],
        ),

        child: Row(
          children: [

            // HOME
            Expanded(
              child: _navItem(
                icon:
                    Icons.home,

                index: 0,
              ),
            ),

            // ALBUM
            Expanded(
              child: _navItem(
                icon:
                    Icons.image,

                index: 1,
              ),
            ),

            // STORY
            Expanded(
              child: _navItem(
                icon:
                    Icons.book,

                index: 2,
              ),
            ),

            // DESTINATION
            Expanded(
              child: _navItem(
                icon:
                    Icons.location_on,

                index: 3,
              ),
            ),

            // PROFILE
            Expanded(
              child: _navItem(
                icon:
                    Icons.person,

                index: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem({

    required IconData icon,

    required int index,
  }) {

    final bool active =
        index == currentIndex;

    return GestureDetector(
      onTap:
          () => onTap(index),

      behavior:
          HitTestBehavior.opaque,

      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          vertical: 6,
        ),

        child: Icon(
          icon,

          size: 28,

          color:
              active
                  ? Colors.blue
                  : Colors.grey,
        ),
      ),
    );
  }
}