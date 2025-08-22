import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

class PlaylistController extends GetxController with WidgetsBindingObserver{
  final audioQuery = OnAudioQuery();
  final audioPlayer = AudioPlayer();

  RxList<SongModel> audio = <SongModel>[].obs;

  RxInt playIndex = 0.obs;
  RxBool isPlaying = false.obs;
  RxString duration = ''.obs;
  RxString position = ''.obs;
  RxDouble max = 0.0.obs;
  RxDouble value = 0.0.obs;
  RxString permissionStatus = ''.obs;
  @override
  void onInit() {
    super.onInit();
      WidgetsBinding.instance.addObserver(this);
    checkPermission();
    if (permissionStatus.value == 'granted') {
      getAudio();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {

      if(Platform.isAndroid){

        final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;
      if(sdkInt>=33){
        if(await Permission.audio.isGranted){
        permissionStatus.value = 'granted';
        getAudio();
      }else{
        permissionStatus.value = 'denied';
      }
      }else{
        if(await Permission.storage.isGranted){
          getAudio();
          permissionStatus.value = 'granted';
        }else{
          permissionStatus.value = 'denied';
        }
      }
      }
      
     
    
      print("Permission after resume: ${permissionStatus.value}");
    }
  }

  /// Update position and duration while playing
  void updatePosition() {
    audioPlayer.durationStream.listen((d) {
      if (d != null) {
        duration.value = d.toString().split(".")[0];
        max.value = d.inSeconds.toDouble();
      }
    });

    audioPlayer.positionStream.listen((p) {
      position.value = p.toString().split(".")[0];
      value.value = p.inSeconds.toDouble();
    });
  }

  /// Seek to a specific duration
  void changeDurationToSeconds(int seconds) {
    var newDuration = Duration(seconds: seconds);
    audioPlayer.seek(newDuration);
  }

  /// Get local audio files
Future<void> getAudio() async {
  // Step 1: Request permission
  var status = await Permission.audio.request();

  if (status.isGranted) {
    try {
      // Step 2: Query songs
      List<SongModel> songs = await audioQuery.querySongs(
        uriType: UriType.EXTERNAL,
        orderType: OrderType.ASC_OR_SMALLER,
        ignoreCase: true,
      );

      // Step 3: Filter out recordings
      songs = songs.where((song) {
        final lowerPath = (song.data).toLowerCase();
        return !lowerPath.contains("recordings") &&
               !lowerPath.contains("call") &&
               !lowerPath.contains("whatsapp") &&
               !lowerPath.contains("telegram") &&
               !lowerPath.contains("voice") &&
               !lowerPath.endsWith('.amr');
      }).toList();
       for (var song in songs) {
        final filePath = song.data;
        final folderName = filePath.split("/").reversed.skip(1).first; // parent folder
        final albumName = song.album ?? "Unknown Album";
        final artistName = song.artist ?? "Unknown Artist";

        print("🎵 ${song.title}");
        print("   📂 Folder: $folderName");
        print("   💿 Album: $albumName");
        print("   👤 Artist: $artistName");
      }
      audio.assignAll(songs);

      print("✅ Found ${songs.length} songs after filtering");
    } catch (e) {
      print("❌ Error fetching songs: $e");
    }
  } else {
    print("❌ Permission denied");
  }
}

  /// Play a selected song
  Future<void> playSong(String? uri, int index) async {
    playIndex.value = index;
    try {
      await audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(uri!)));
      audioPlayer.play();
      isPlaying(true);
      updatePosition();
    } on Exception catch (e) {
      print("Error playing song: $e");
    }
  }

  /// Request permission depending on Android version
  Future<void> checkPermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      if (sdkInt >= 33) {
        if (await Permission.audio.request().isGranted) {
          permissionStatus.value = 'granted';
          print(permissionStatus);
          getAudio();
          print("Audio permission granted.");
        } else {
          permissionStatus.value = 'denied';

          if (permissionStatus.value == 'denied') {
            await Permission.audio.request().isGranted;
            if (await Permission.audio.isGranted) {
              permissionStatus.value = 'granted';
              getAudio();
              print(permissionStatus);
            } else {
              permissionStatus.value = 'denied';
              await openAppSettings();
             
            }
          } else {
            permissionStatus.value = 'denied';
            print(permissionStatus);
          }
        }
      } else {
        if (await Permission.storage.request().isGranted) {
          permissionStatus.value = 'granted';
          getAudio();
          print(permissionStatus);
          print("Audio permission granted.");
        } else {
          permissionStatus.value = 'denied';

          if (permissionStatus.value == 'denied') {
            await Permission.storage.request().isGranted;
            if (await Permission.storage.isGranted) {
              permissionStatus.value = 'granted';
              getAudio();
              print(permissionStatus);
            } else {
              permissionStatus.value = 'denied';
              await openAppSettings();
              print(permissionStatus);
              
            }
          } else {
            permissionStatus.value = 'denied';
            print(permissionStatus);
          }
        }
      }
    }
  }
}
