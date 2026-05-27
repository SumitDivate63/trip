import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'providers/media_provider.dart';
import 'providers/upload_provider.dart';
import 'models/media_model.dart';
import 'video_player_screen.dart';

class VideosScreen extends StatelessWidget {
  const VideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uploadProvider = context.watch<UploadProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF131313),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                if (uploadProvider.isUploading)
                  LinearProgressIndicator(value: uploadProvider.uploadProgress),
                Expanded(child: _buildVideoGrid(context)),
              ],
            ),
          ),
          _buildFAB(context),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Row(
        children: [
          Text(
            'TripNest Videos',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF00f2ff)),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoGrid(BuildContext context) {
    final mediaProvider = context.watch<MediaProvider>();

    return StreamBuilder<List<MediaModel>>(
      stream: mediaProvider.videosStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.redAccent)),
          ));
        }
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final videos = snapshot.data!;
        if (videos.isEmpty) return const Center(child: Text('No videos yet.'));

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.8,
          ),
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final media = videos[index];
            return GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => VideoPlayerScreen(videoUrl: media.mediaUrl)),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: CachedNetworkImage(
                            imageUrl: media.thumbnailUrl ?? '',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorWidget: (_, __, ___) => Container(color: Colors.grey[900], child: const Icon(Icons.videocam)),
                          ),
                        ),
                        const Icon(Icons.play_circle_fill, size: 40, color: Colors.white70),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(media.fileName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Positioned(
      right: 24,
      bottom: 120,
      child: FloatingActionButton(
        onPressed: () async {
          final result = await context.read<UploadProvider>().uploadVideo();
          if (result != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(result)),
            );
          }
        },
        backgroundColor: const Color(0xFF7000ff),
        child: const Icon(Icons.video_call, color: Colors.white),
      ),
    );
  }
}
