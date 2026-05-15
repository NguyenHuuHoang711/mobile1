import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../providers/index.dart';
import 'guide_detail.dart';
import 'news_detail.dart';
import 'tour_detail.dart';
import 'search_screen.dart'; // Thêm import trang Search vào đây

/*
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _HeaderSection(),
            SizedBox(height: 10),

            _TopJourneysSection(),
            _BestGuidesSection(),
            _TopExperiencesSection(),
            _FeaturedToursSection(),
            _TravelNewsSection(),

            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

*/

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GuideProvider>().fetchGuides(limit: 6);
      context.read<TourProvider>().fetchTours(limit: 6);
      context.read<NewsProvider>().fetchNews(limit: 6);
    });
  }

  Future<void> _refresh() async {
    await Future.wait([
      context.read<GuideProvider>().fetchGuides(limit: 6),
      context.read<TourProvider>().fetchTours(limit: 6),
      context.read<NewsProvider>().fetchNews(limit: 6),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Consumer3<GuideProvider, TourProvider, NewsProvider>(
          builder: (context, guideProvider, tourProvider, newsProvider, _) {
            final isLoading =
                guideProvider.isLoading ||
                tourProvider.isLoading ||
                newsProvider.isLoading;

            return ListView(
              children: [
                _Header(
                  onTapSearch: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    );
                  },
                ),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                const _SectionTitle(title: 'Best Guides'),
                SizedBox(
                  height: 210,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: guideProvider.guides.length,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemBuilder: (context, index) {
                      final guide = guideProvider.guides[index];
                      return _GuideCard(
                        name: guide.user.fullName,
                        location: guide.location,
                        avatar:
                            guide.user.avatarUrl ??
                            'https://images.unsplash.com/photo-1527980965255-d3b416303d12?auto=format&fit=crop&q=80&w=200',
                        rating: guide.ratingAvg,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  GuideDetailScreen(guideId: guide.userId),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const _SectionTitle(title: 'Featured Tours'),
                ...tourProvider.tours.map(
                  (tour) => _TourTile(
                    title: tour.title,
                    providerName: tour.provider.fullName,
                    price: '\$${tour.price}',
                    image: tour.images.isNotEmpty
                        ? tour.images.first
                        : 'https://images.unsplash.com/photo-1488646953014-85cb44e25828?auto=format&fit=crop&q=80&w=600',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TourDetailScreen(
                            title: tour.title,
                            price: '\$${tour.price}',
                            imgUrl: tour.images.isNotEmpty
                                ? tour.images.first
                                : 'https://images.unsplash.com/photo-1488646953014-85cb44e25828?auto=format&fit=crop&q=80&w=600',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const _SectionTitle(title: 'Travel News'),
                ...newsProvider.news.map(
                  (news) => _NewsTile(
                    title: news.title,
                    subtitle: news.excerpt.isEmpty ? news.body : news.excerpt,
                    image:
                        news.imageUrl ??
                        'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&q=80&w=600',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => NewsDetailScreen(
                            title: news.title,
                            date: news.datePublished.toString().split(' ')[0],
                            imgUrl:
                                news.imageUrl ??
                                'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&q=80&w=600',
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onTapSearch;
  const _Header({required this.onTapSearch});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 220,
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(
                'http://192.168.1.44:5000/resource/images/danang.png',
              ),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            color: Colors.black.withOpacity(0.25),
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
            child: const Align(
              alignment: Alignment.topLeft,
              child: Text(
                'Explore',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: -24,
          child: InkWell(
            onTap: onTapSearch,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  const Icon(Icons.search, color: hintColor),
                  const SizedBox(width: 10),
                  Expanded(
                    // Thêm Expanded bao quanh Text
                    child: Text(
                      'Hi, where do you want to explore?',
                      style: const TextStyle(color: hintColor),
                      overflow:
                          TextOverflow.ellipsis, // Thêm để cắt chữ nếu quá dài
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 12),
      child: Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final String name;
  final String location;
  final String avatar;
  final double rating;
  final VoidCallback onTap;

  const _GuideCard({
    required this.name,
    required this.location,
    required this.avatar,
    required this.rating,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: onTap,
        child: Card(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundImage: NetworkImage(
                    'http://192.168.1.44:5000/$avatar',
                  ),
                  onBackgroundImageError: (exception, stackTrace) {},
                  child: avatar.isEmpty ? const Icon(Icons.person) : null,
                ),
                const SizedBox(height: 12),
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(
                  location,
                  style: const TextStyle(color: hintColor, fontSize: 12),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 14),
                    const SizedBox(width: 4),
                    Text(rating.toStringAsFixed(1)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TourTile extends StatelessWidget {
  final String title;
  final String providerName;
  final String price;
  final String image;
  final VoidCallback onTap;

  const _TourTile({
    required this.title,
    required this.providerName,
    required this.price,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          'http://192.168.1.44:5000/$image',
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 64,
              height: 64,
              color: Colors.grey[300],
              child: const Icon(Icons.image_not_supported),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 64,
              height: 64,
              color: Colors.grey[300],
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
        ),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(providerName),
      trailing: Text(
        price,
        style: const TextStyle(
          color: primaryColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _NewsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String image;
  final VoidCallback onTap;

  const _NewsTile({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          'http://192.168.1.44:5000/$image',
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 64,
              height: 64,
              color: Colors.grey[300],
              child: const Icon(Icons.image_not_supported),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 64,
              height: 64,
              color: Colors.grey[300],
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
        ),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
    );
  }
}
