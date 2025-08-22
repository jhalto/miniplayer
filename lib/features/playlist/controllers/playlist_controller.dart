import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

class PlaylistController extends GetxController {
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
    checkPermission();
    if(permissionStatus.value == 'granted'){
      getAudio();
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
    try {
      List<SongModel> songs = await audioQuery.querySongs(
        uriType: UriType.EXTERNAL,
        orderType: OrderType.ASC_OR_SMALLER,
        sortType: null,
        ignoreCase: true,
      );
      audio.assignAll(songs);
      print("Found ${songs.length} songs");
    } catch (e) {
      print("Error fetching songs: $e");
    }
  }

  /// Play a selected song
  Future<void> playSong(String? uri, int index) async {
    playIndex.value = index;
    try {
      await audioPlayer.setAudioSource(
        AudioSource.uri(Uri.parse(uri!)),
      );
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
          print("Audio permission granted.");
        }else {
          permissionStatus.value = 'denied';
          
          if(permissionStatus.value == 'denied'){
            
            if(await Permission.audio.request().isGranted){
                permissionStatus.value = 'granted';
            }
            
           
            print(permissionStatus);
          }else{
            permissionStatus.value = 'denied';
            print(permissionStatus);
          }
          
        }
      } else {
        if (await Permission.storage.isGranted) {
          permissionStatus.value = 'granted';
          print("Storage permission granted.");
        } else if (await Permission.storage.request().isGranted) {
          permissionStatus.value = 'granted';
          print("Storage permission granted after request.");
        } else {
          permissionStatus.value = 'denied';
          openAppSettings();
        }
      }
    }
  }
}
