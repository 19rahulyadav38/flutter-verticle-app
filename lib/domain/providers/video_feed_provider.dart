import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/video_repository.dart';
import '../../data/models/video_model.dart';

final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepository();
});

final videoFeedProvider = FutureProvider<List<VideoModel>>((ref) async {
  final repository = ref.watch(videoRepositoryProvider);
  return await repository.fetchVideos();
});

final currentVideoIndexProvider = StateProvider<int>((ref) => 0);
