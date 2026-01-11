import '../models/leader_model.dart';
import '../models/post_model.dart';
import '../reels/reel_model.dart';

// 🔹 Leaders
final leaders = [
  Leader(
    id: 'l1',
    name: 'Rabbi Abraham Cohen',
    faith: 'Judaism',
    profileImage: 'https://i.pravatar.cc/150?img=3',
  ),
  Leader(
    id: 'l2',
    name: 'Pastor John Smith',
    faith: 'Christianity',
    profileImage: 'https://i.pravatar.cc/150?img=5',
  ),
  Leader(
    id: 'l3',
    name: 'Imam Ahmed Ali',
    faith: 'Islam',
    profileImage: 'https://i.pravatar.cc/150?img=8',
  ),
];
List<Post> posts = [
  Post(
    id: 'p1',
    leader: leaders[0],
    caption:
        'Faith is not about everything turning out okay. Faith is about being okay no matter how things turn out.',
    imageUrl: 'https://picsum.photos/seed/faith1/600/400',
    likeCount: 98,
  ),
  Post(
    id: 'p2',
    leader: leaders[1],
    caption: 'Trust in God’s timing. Everything happens for a reason.',
    imageUrl: 'https://picsum.photos/seed/faith2/600/400',
    likeCount: 123,
  ),
  Post(
    id: 'p3',
    leader: leaders[2],
    caption: 'Prayer is the key to inner peace.',
    imageUrl: 'https://picsum.photos/seed/faith3/600/400',
    likeCount: 211,
  ),
];

final List<Reel> dummyReels = [
  Reel(
    id: 'r1',
    authorName: 'Rabbi Abraham Cohen',
    faith: 'Judaism',
    text: 'Take a moment today to reflect and pray. Silence strengthens faith.',
    imageUrl: 'https://images.unsplash.com/photo-1529070538774-1843cb3265df',
    likeCount: 120,
  ),
  Reel(
    id: 'r2',
    authorName: 'Imam Ahmed Ali',
    faith: 'Islam',
    text: 'Prayer is the light that guides the heart in darkness.',
    imageUrl: 'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee',
    likeCount: 210,
  ),
  Reel(
    id: 'r3',
    authorName: 'Pastor John Smith',
    faith: 'Christianity',
    text: 'Trust God even when the path feels unclear.',
    imageUrl: 'https://images.unsplash.com/photo-1509021436665-8f07dbf5bf1d',
    likeCount: 98,
  ),
  Reel(
    id: 'r4',
    authorName: 'Buddhist Monk Tenzin',
    faith: 'Buddhism',
    text: 'Peace comes from within. Do not seek it without.',
    imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470',
    likeCount: 165,
  ),
  Reel(
    id: 'r5',
    authorName: 'Spiritual Guide Anaya',
    faith: 'Spiritual',
    text: 'Stillness is where clarity is born.',
    imageUrl: 'https://images.unsplash.com/photo-1496307042754-b4aa456c4a2d',
    likeCount: 142,
  ),
];
