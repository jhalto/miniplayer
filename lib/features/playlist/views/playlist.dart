import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:miniplayer/core/const/app_colors.dart';
import 'package:miniplayer/features/player/views/player.dart';
import 'package:miniplayer/features/playlist/controllers/playlist_controller.dart';
import 'package:on_audio_query/on_audio_query.dart';

class Playlist extends GetView<PlaylistController> {
  const Playlist({super.key});

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      backgroundColor: AppColors.darkColor,
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.search, color: AppColors.bgColor),
          ),
        ],
        leading: Icon(Icons.sort_rounded, color: AppColors.bgColor),
        title: Text(
          "Musics",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if(controller.permissionStatus.value == 'denied'){
          return Center(
            child: Text("You need to give permission to get Audio"),
          );
        }
        
        return Padding(
          padding: EdgeInsets.all(5),
          child: ListView.builder(
            physics: BouncingScrollPhysics(),
            itemCount: controller.audio.length,
            itemBuilder: (context, index) {
              final audio = controller.audio[index]; 
             return Container(
              margin: EdgeInsets.only(bottom: 2),
              decoration: BoxDecoration(
                color:AppColors.bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Obx(
                () => ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Text(
                    audio.displayNameWOExt,
                    
                  ),
                  subtitle: Text(
                    "${audio.artist}",
                    style: TextStyle(fontSize: 12),
                  ),
                  leading: QueryArtworkWidget(
                    id: audio.id,
                    type: ArtworkType.AUDIO,
                    nullArtworkWidget: Icon(
                      Icons.music_note,
                      size: 32,
                      color:AppColors.whiteColor,
                    ),
                  ),
                  trailing:
                      controller.playIndex == index &&
                          controller.isPlaying.value
                      ? Icon(Icons.play_arrow, color:AppColors.whiteColor)
                      : null,
                  onTap: () {
                    Get.to(() => Player(data: controller.audio, index: index,));

                    controller.playSong(audio.uri, index);
                  },
                ),
              ),
            );}
          ),
        );
      }),
    );
  }
}
