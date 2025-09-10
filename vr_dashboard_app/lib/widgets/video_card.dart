import 'package:flutter/material.dart';
import 'package:chewie/chewie.dart';

class VideoCard extends StatelessWidget {
  final ChewieController controller;

  const VideoCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0,6))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 16/9,
          child: Chewie(controller: controller),
        ),
      ),
    );
  }
}
