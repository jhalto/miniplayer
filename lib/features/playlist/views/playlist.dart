import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:miniplayer/core/const/app_colors.dart';
import 'package:miniplayer/features/playlist/controllers/playlist_controller.dart';
import 'package:on_audio_query/on_audio_query.dart';

class Playlist extends GetView<PlaylistController> {
  const Playlist({super.key});

  @override
  Widget build(BuildContext context) {
    controller;
    return Scaffold(
      backgroundColor:AppColors.darkColor,
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.search, color:AppColors.bgColor),
          ),
        ],
        leading: Icon(Icons.sort_rounded, color:AppColors.bgColor),
        title: Text(
          "Musics",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Text("dsfijlsa"),
      )
    );
  }
}
