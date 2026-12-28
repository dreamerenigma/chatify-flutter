import 'dart:developer';
import 'dart:io';
import 'package:chatify/api/channel_api.dart';
import 'package:chatify/features/channel/models/channel_model.dart';
import 'package:getxify/getxify.dart';

class PhotoChannelController extends GetxController {
  final RxString image = ''.obs;

  ChannelModel? channel;

  PhotoChannelController({required String image, this.channel}) {
    this.image.value = image;
  }

  void setChannel(ChannelModel channel) {
    this.channel = channel;
    image.value = channel.image;
  }

  Future<void> updateChannelImage(String channelId, String imagePath,) async {
    try {
      final file = File(imagePath);

      if (!await file.exists()) {
        log('Channel image file does not exist: $imagePath');
        return;
      }

      final newImagePath = await ChannelApi.uploadChannelImage(channelId, file);

      if (newImagePath == null) {
        log('Failed to update channel image');
        return;
      }

      image.value = newImagePath;

      log('Channel image updated: $newImagePath');
    } catch (e, stackTrace) {
      log('Error updating channel image: $e', stackTrace: stackTrace);
    }
  }

  Future<void> deleteChannelImage(String channelId) async {
    try {
      final imagePath = image.value;

      if (imagePath.isEmpty || imagePath == 'null') return;

      image.value = '';

      log('Channel image deleted');
    } catch (e, stackTrace) {
      log('Error deleting channel image: $e', stackTrace: stackTrace);
    }
  }

  void clearImage() {
    image.value = '';
  }
}
