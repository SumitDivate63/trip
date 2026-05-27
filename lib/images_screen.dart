import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'providers/media_provider.dart';
import 'providers/upload_provider.dart';
import 'models/media_model.dart';

class ImagesScreen extends StatelessWidget {
  const ImagesScreen({super.key});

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
                _buildHeader(context),
                if (uploadProvider.isUploading)
                  LinearProgressIndicator(value: uploadProvider.uploadProgress),
                _buildChips(),
                Expanded(
                  child: _buildImageGrid(context),
                ),
              ],
            ),
          ),
          _buildFAB(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.menu, color: Color(0xFF00f2ff)),
          ),
          const Expanded(
            child: Text(
              'TripNest Images',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF00f2ff),
              ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search, color: Color(0xFFb9cacb)),
          ),
        ],
      ),
    );
  }

  Widget _buildChips() {
    final categories = ['All Media', 'Landscape', 'Night City', 'Beach Life'];
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isSelected = index == 0;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Chip(
              label: Text(categories[index]),
              backgroundColor: isSelected ? const Color(0xFF00f2ff) : const Color(0xFF2a2a2a),
              labelStyle: TextStyle(
                color: isSelected ? const Color(0xFF00363a) : const Color(0xFFb9cacb),
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context) {
    final mediaProvider = context.watch<MediaProvider>();

    return StreamBuilder<List<MediaModel>>(
      stream: mediaProvider.imagesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Text('Error: ${snapshot.error}\n\nNote: You might need to create a composite index in Firestore for the media collection.', 
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.redAccent)),
          ));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No images yet.', style: TextStyle(color: Colors.white54)));
        }

        final images = snapshot.data!;
        return MasonryGridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          itemCount: images.length,
          itemBuilder: (context, index) {
            final media = images[index];
            return GestureDetector(
              onTap: () => _openFullscreen(context, media.mediaUrl),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CachedNetworkImage(
                  imageUrl: media.mediaUrl,
                  placeholder: (context, url) => Container(height: 200, color: Colors.white10),
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openFullscreen(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(backgroundColor: Colors.transparent),
          body: Center(child: InteractiveViewer(child: CachedNetworkImage(imageUrl: url))),
        ),
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Positioned(
      right: 24,
      bottom: 120,
      child: FloatingActionButton(
        onPressed: () async {
          final result = await context.read<UploadProvider>().uploadImages();
          if (result != null && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(result)),
            );
          }
        },
        backgroundColor: const Color(0xFF7000ff),
        child: const Icon(Icons.add_photo_alternate, color: Colors.white),
      ),
    );
  }
}
