import '../models/video_model.dart';

class VideoRepository {
  Future<List<VideoModel>> fetchVideos() async {
    await Future.delayed(const Duration(milliseconds: 1500)); // Simulate network latency
    return [
      const VideoModel(
        id: '1',
        title: 'Episode 1: The Beginning',
        url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'
      ),
      const VideoModel(
        id: '2',
        title: 'Episode 2: The Secret',
        url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4'
      ),
      const VideoModel(
        id: '3',
        title: 'Episode 3: The Betrayal',
        url: 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4'
      ),
    ];
  }
}
