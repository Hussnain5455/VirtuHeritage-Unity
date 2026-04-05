import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

const String _firestoreDatabaseId = 'newdatabase';

/// Seeds monument and hotspot data into Firebase.
/// Call this once to populate the database.
class DataSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: _firestoreDatabaseId,
  );

  /// Main seed function - seeds monuments and hotspots
  Future<Map<String, dynamic>> seedAllData() async {
    try {
      print('[Seeder] Starting data seeding...');

      // Step 1: Remove Faisal Mosque if it exists
      await _removeFaisalMosque();

      // Step 2: Add or update the three live monuments
      final badshahiId = await _ensureMonument(
        name: 'Badshahi Mosque',
        description:
            'The Badshahi Mosque is a Mughal-era congregational mosque in Lahore, Pakistan. '
            'Commissioned by the sixth Mughal Emperor Aurangzeb in 1671 and completed in 1673, '
            'it is one of the largest mosques in the world. The mosque is an iconic symbol of '
            'Lahore and a major tourist attraction, known for its grand Mughal architecture, '
            'extensive marble and red sandstone decoration, and its massive courtyard that can '
            'accommodate over 100,000 worshippers.',
        isPublished: true,
      );

      final wazirKhanId = await _ensureMonument(
        name: 'Wazir Khan Mosque',
        description:
            'The Wazir Khan Mosque is a 17th-century Mughal-era mosque located in the Walled City '
            'of Lahore, Pakistan. It was commissioned during the reign of Emperor Shah Jahan by '
            'Hakim Ilm-ud-din Ansari, who was the court physician and later became the governor '
            'of Lahore with the title Wazir Khan. Built between 1634 and 1641, the mosque is '
            'considered to be the most ornately decorated Mughal-era mosque, famous for its '
            'elaborate faience tile work, fresco paintings, and calligraphy.',
        isPublished: true,
      );

      final shahiQilaId = await _ensureMonument(
        name: 'Shahi Qila',
        description:
            'The Lahore Fort, also known as Shahi Qila, is a citadel in the city of Lahore, '
            'Pakistan. The fortress is located at the northern end of the Walled City of Lahore '
            'and spreads over an area greater than 20 hectares. It contains 21 notable monuments, '
            'some of which date to the era of Emperor Akbar. The Lahore Fort was inscribed as a '
            'UNESCO World Heritage Site in 1981 along with the Shalimar Gardens. It represents '
            'the artistic and aesthetic brilliance of the Mughal dynasty.',
        isPublished: true,
      );

      print('[Seeder] Monuments ensured: Badshahi=$badshahiId, WazirKhan=$wazirKhanId, ShahiQila=$shahiQilaId');

      // Step 3: Add hotspots for each monument
      await _seedHotspotsForBadshahiMosque(badshahiId);
      await _seedHotspotsForWazirKhanMosque(wazirKhanId);
      await _seedHotspotsForShahiQila(shahiQilaId);

      print('[Seeder] Data seeding completed successfully!');
      return {'success': true, 'message': 'All data seeded successfully!'};
    } catch (e) {
      print('[Seeder] Error: $e');
      return {'success': false, 'message': 'Seeding error: ${e.toString()}'};
    }
  }

  /// Removes Faisal Mosque from monuments collection
  Future<void> _removeFaisalMosque() async {
    print('[Seeder] Checking for Faisal Mosque to remove...');
    final query = await _firestore
        .collection('monuments')
        .where('name', isEqualTo: 'Faisal Mosque')
        .get();

    // Also check for variations
    final query2 = await _firestore
        .collection('monuments')
        .where('name', isEqualTo: 'Fasil Mosque')
        .get();

    final query3 = await _firestore
        .collection('monuments')
        .where('name', isEqualTo: 'Faisal Masjid')
        .get();

    final allDocs = [...query.docs, ...query2.docs, ...query3.docs];

    if (allDocs.isNotEmpty) {
      for (var doc in allDocs) {
        print('[Seeder] Deleting Faisal Mosque variant: ${doc.id} (${doc.data()['name']})');

        // Also delete associated hotspots
        final hotspots = await _firestore
            .collection('hotspots')
            .where('monumentId', isEqualTo: doc.id)
            .get();
        for (var hotspot in hotspots.docs) {
          await hotspot.reference.delete();
        }

        await doc.reference.delete();
      }
      print('[Seeder] Faisal Mosque removed successfully');
    } else {
      print('[Seeder] No Faisal Mosque found to remove');
    }
  }

  /// Ensures a monument exists; creates if missing, updates if found.
  /// Returns the document ID.
  Future<String> _ensureMonument({
    required String name,
    required String description,
    required bool isPublished,
  }) async {
    // Check if monument already exists
    final query = await _firestore
        .collection('monuments')
        .where('name', isEqualTo: name)
        .get();

    if (query.docs.isNotEmpty) {
      // Update existing monument to published
      final docId = query.docs.first.id;
      await _firestore.collection('monuments').doc(docId).update({
        'isPublished': isPublished,
        'description': description,
        'publishedAt': isPublished ? FieldValue.serverTimestamp() : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('[Seeder] Updated existing monument: $name ($docId)');
      return docId;
    } else {
      // Create new monument
      final docRef = await _firestore.collection('monuments').add({
        'name': name,
        'description': description,
        'imageUrl': '',
        'isPublished': isPublished,
        'publishedAt': isPublished ? FieldValue.serverTimestamp() : null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('[Seeder] Created new monument: $name (${docRef.id})');
      return docRef.id;
    }
  }

  /// Check if hotspots already exist for a monument
  Future<bool> _hasHotspots(String monumentId) async {
    final query = await _firestore
        .collection('hotspots')
        .where('monumentId', isEqualTo: monumentId)
        .limit(1)
        .get();
    return query.docs.isNotEmpty;
  }

  /// Add a single hotspot
  Future<void> _addHotspot({
    required String monumentId,
    required String title,
    required String description,
    required String type,
    required double positionX,
    required double positionY,
  }) async {
    await _firestore.collection('hotspots').add({
      'monumentId': monumentId,
      'title': title,
      'description': description,
      'type': type,
      'positionX': positionX,
      'positionY': positionY,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // =============================================
  // BADSHAHI MOSQUE HOTSPOTS (7 hotspots)
  // =============================================
  Future<void> _seedHotspotsForBadshahiMosque(String monumentId) async {
    if (await _hasHotspots(monumentId)) {
      print('[Seeder] Badshahi Mosque already has hotspots, skipping...');
      return;
    }
    print('[Seeder] Adding hotspots for Badshahi Mosque...');

    await _addHotspot(
      monumentId: monumentId,
      title: 'Main Entrance Gate',
      description:
          'The grand main entrance of the Badshahi Mosque, featuring a massive gateway '
          'built with red sandstone. This imposing structure rises to a height of about '
          '21 meters and is adorned with intricate fresco paintings and carved marble panels.',
      type: 'info',
      positionX: 50.0,
      positionY: 85.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Main Prayer Hall',
      description:
          'The main prayer hall of the Badshahi Mosque can accommodate over 10,000 '
          'worshippers. The interior is decorated with stucco tracery and fresco paintings '
          'with floral motifs. The hall features a large marble-paved floor and stunning arched niches.',
      type: 'info',
      positionX: 50.0,
      positionY: 30.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Central Courtyard',
      description:
          'The vast open courtyard of the mosque is one of the largest in the world, '
          'measuring 276,000 square feet. It can hold around 100,000 worshippers during '
          'Eid prayers. The courtyard features a central ablution pool and is paved with '
          'red sandstone.',
      type: 'navigation',
      positionX: 50.0,
      positionY: 55.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Minaret Tower',
      description:
          'One of the four towering minarets at each corner of the mosque. Each minaret '
          'stands approximately 57 meters tall with three tiers. Visitors can climb the '
          'spiral staircase inside for panoramic views of Lahore.',
      type: 'info',
      positionX: 15.0,
      positionY: 20.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Audio: History of Badshahi Mosque',
      description:
          'Listen to the rich history of the Badshahi Mosque narrated by expert historians. '
          'Learn about its construction under Emperor Aurangzeb, the Sikh and British periods, '
          'and its restoration in modern Pakistan.',
      type: 'audio',
      positionX: 75.0,
      positionY: 45.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Marble Dome',
      description:
          'The three grand marble domes of the prayer hall are a defining feature of the '
          'mosque. The central dome is the largest, flanked by two smaller domes. They are '
          'decorated with white marble and intricate floral patterns in Mughal style.',
      type: 'info',
      positionX: 50.0,
      positionY: 15.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: '3D Model: Mosque Architecture',
      description:
          'Explore a detailed 3D model of the Badshahi Mosque architecture. Examine the '
          'red sandstone construction, marble inlays, and the geometric precision of '
          'Mughal architectural design up close.',
      type: '3d',
      positionX: 30.0,
      positionY: 65.0,
    );

    print('[Seeder] 7 hotspots added for Badshahi Mosque');
  }

  // =============================================
  // WAZIR KHAN MOSQUE HOTSPOTS (6 hotspots)
  // =============================================
  Future<void> _seedHotspotsForWazirKhanMosque(String monumentId) async {
    if (await _hasHotspots(monumentId)) {
      print('[Seeder] Wazir Khan Mosque already has hotspots, skipping...');
      return;
    }
    print('[Seeder] Adding hotspots for Wazir Khan Mosque...');

    await _addHotspot(
      monumentId: monumentId,
      title: 'Chowk Entrance Gateway',
      description:
          'The ornate entrance to the mosque from the Walled City\'s Delhi Gate bazaar. '
          'This gateway leads to the Chowk, a rectangular forecourt surrounded by small '
          'cells (hujras) originally used as shops whose rent funded the mosque\'s upkeep.',
      type: 'info',
      positionX: 50.0,
      positionY: 90.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Kashi Kari Tile Work',
      description:
          'The famous faience (Kashi Kari) tile work of Wazir Khan Mosque is considered '
          'the finest in the Mughal world. These colorful glazed tiles depict floral and '
          'geometric patterns in vibrant blues, greens, yellows, and oranges, covering '
          'large portions of the mosque\'s facades.',
      type: 'info',
      positionX: 35.0,
      positionY: 40.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Fresco Paintings Gallery',
      description:
          'The interior walls and ceilings feature exquisite Mughal-era fresco paintings '
          'with floral arabesques, geometric patterns, and calligraphic inscriptions. '
          'These frescoes have been partially restored by the Aga Khan Trust for Culture.',
      type: 'video',
      positionX: 60.0,
      positionY: 35.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Audio: Calligraphy Tour',
      description:
          'Listen to expert commentary on the intricate calligraphy found throughout the '
          'mosque. Various Quranic verses and Persian poetry are inscribed in beautiful '
          'Nastaliq and Thuluth scripts by master calligraphers of the Mughal court.',
      type: 'audio',
      positionX: 45.0,
      positionY: 50.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Central Prayer Chamber',
      description:
          'The five-arched prayer chamber faces the spacious courtyard. The central arch '
          'is larger than the flanking ones and houses the mihrab (prayer niche). The chamber '
          'has been beautifully decorated with tile mosaic, carved brick, and fresco work.',
      type: 'navigation',
      positionX: 50.0,
      positionY: 25.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: '3D Model: Tile Patterns',
      description:
          'Interact with a detailed 3D recreation of the famous Kashi Kari tile patterns. '
          'Zoom in to examine individual tiles and learn about the traditional Multani '
          'tile-making techniques used in the 17th century.',
      type: '3d',
      positionX: 20.0,
      positionY: 60.0,
    );

    print('[Seeder] 6 hotspots added for Wazir Khan Mosque');
  }

  // =============================================
  // SHAHI QILA (LAHORE FORT) HOTSPOTS (7 hotspots)
  // =============================================
  Future<void> _seedHotspotsForShahiQila(String monumentId) async {
    if (await _hasHotspots(monumentId)) {
      print('[Seeder] Shahi Qila already has hotspots, skipping...');
      return;
    }
    print('[Seeder] Adding hotspots for Shahi Qila...');

    await _addHotspot(
      monumentId: monumentId,
      title: 'Alamgiri Gate',
      description:
          'The Alamgiri Gate is the main entrance to the Lahore Fort, built by Emperor '
          'Aurangzeb in 1674. This imposing gateway faces the iconic Badshahi Mosque and '
          'is considered one of the finest examples of Mughal military architecture. It '
          'features semi-circular bastions and decorative panels.',
      type: 'info',
      positionX: 45.0,
      positionY: 80.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Sheesh Mahal (Mirror Palace)',
      description:
          'The Sheesh Mahal, or Palace of Mirrors, was built during the reign of Emperor '
          'Shah Jahan in 1631. Its walls and ceilings are inlaid with reflective glass tiles '
          'and precious stones that create a dazzling effect when illuminated. It was used '
          'as a royal chamber for the Mughal empress.',
      type: 'info',
      positionX: 65.0,
      positionY: 30.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Naulakha Pavilion',
      description:
          'The Naulakha Pavilion is a small marble structure with a distinctive curvilinear '
          'Bengali-style roof. Built by Shah Jahan at a cost of nine lakhs (900,000 rupees), '
          'it is decorated with intricate pietra dura inlay work using semi-precious stones '
          'like lapis lazuli, carnelian, and onyx.',
      type: 'info',
      positionX: 70.0,
      positionY: 45.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Audio: Fort History Timeline',
      description:
          'Listen to a comprehensive audio narration covering the Lahore Fort\'s history '
          'from its earliest mud-brick origins in the 11th century through the Mughal era, '
          'Sikh period, British colonial modifications, and modern-day preservation efforts.',
      type: 'audio',
      positionX: 35.0,
      positionY: 55.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Diwan-e-Aam (Hall of Public Audience)',
      description:
          'The Diwan-e-Aam is a large courtyard where the Mughal emperor would hold public '
          'audiences and hear petitions from common people. Built with 40 pillars supporting '
          'beautifully carved arches, it showcases the grandeur of Mughal court life.',
      type: 'navigation',
      positionX: 50.0,
      positionY: 50.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: 'Moti Masjid (Pearl Mosque)',
      description:
          'The small yet exquisite Moti Masjid was built by Emperor Shah Jahan exclusively '
          'for the royal family\'s private prayers. Constructed entirely of white marble, '
          'its small scale and refined decoration make it one of the most intimate and '
          'beautiful mosques in the subcontinent.',
      type: 'info',
      positionX: 80.0,
      positionY: 35.0,
    );

    await _addHotspot(
      monumentId: monumentId,
      title: '3D Model: Fort Layout',
      description:
          'Explore an interactive 3D reconstruction of the entire Lahore Fort complex. '
          'Navigate through the 21 notable monuments within the fort, including palaces, '
          'halls, mosques, and gardens that span multiple Mughal reigns.',
      type: '3d',
      positionX: 25.0,
      positionY: 40.0,
    );

    print('[Seeder] 7 hotspots added for Shahi Qila');
  }
}
