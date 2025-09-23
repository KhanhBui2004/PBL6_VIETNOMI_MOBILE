import 'package:flutter/material.dart';
import 'package:pbl6_vietnomi_mobile/core/constants/app_colors.dart';

class NotiCard extends StatelessWidget {
  const NotiCard({
    super.key,
    required String time,
    required String title,
    Color color = Colors.white,
  }) : _time = time,
       _title = title,
       _color = color;

  final String _time;
  final String _title;
  final Color _color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _color,
        border: Border(
          bottom: BorderSide(color: AppColors.placeholder, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(backgroundColor: AppColors.orange, radius: 5),
          SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_title, style: TextStyle(color: AppColors.primary)),
              Text(_time),
            ],
          ),
        ],
      ),
    );
  }
}
