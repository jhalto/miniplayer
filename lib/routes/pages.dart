import 'package:get/get.dart';
import 'package:miniplayer/features/player/bindings/player_bindings.dart';
import 'package:miniplayer/features/player/views/player.dart';
import 'package:miniplayer/features/playlist/bindings/playlist_binding.dart';
import 'package:miniplayer/features/playlist/views/playlist.dart';
import 'package:miniplayer/routes/routes.dart';

class Pages {
  
   static List<GetPage<dynamic>> pages =[
     
     GetPage(name: Routes.playlist, page: () => Playlist(), binding: PlaylistBinding()),
    //  GetPage(name: Routes.player, page: () => Player(), binding: PlayerBindings())


   ];

}