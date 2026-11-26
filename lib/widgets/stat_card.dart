import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color warna;
  StatCard({required this.icon, required this.label, required this.value, required this.warna});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        CircleAvatar(radius: 22, backgroundColor: warna.withOpacity(0.15), child: Icon(icon, color: warna)),
        SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$value', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: warna)),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      ]),
    );
  }
}