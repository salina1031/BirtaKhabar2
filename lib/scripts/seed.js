/**
 * BirtaKhabar – seed Firestore
 * 1. npm install firebase-admin
 * 2. Put serviceAccountKey.json in this folder
 * 3. node seed.js
 */

const path = require('path');
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

let serviceAccount;
try {
  serviceAccount = require(path.join(__dirname, 'serviceAccountKey.json'));
} catch (e) {
  console.error(
    '\nMissing serviceAccountKey.json\n' +
      'Firebase Console → Project settings → Service accounts → Generate new private key\n' +
      'Save as serviceAccountKey.json next to seed.js\n'
  );
  process.exit(1);
}

initializeApp({
  credential: cert(serviceAccount),
});

const db = getFirestore();

const articles = [
  // ——— Recent Bhote Koshi / Nepal flood (Aug 2026) ———
  {
    title: 'Bhote Koshi flash flood: 626 bodies recovered, about 2,400 still missing',
    content:
      'According to a Government of Nepal briefing on 29 August 2026, search teams have recovered 626 bodies after the devastating flash floods along the Bhote Koshi and downstream river system that began on 26 August. Around 2,400 people remain unaccounted for. Over 4,450 people have been rescued so far, including more than 187 foreign nationals. Figures may change as operations continue. Officials urge the public and media to rely only on verified government updates.',
    category: 'Emergency',
  },
  {
    title: 'Rescue operations ongoing in Rasuwa, Nuwakot, Dhading and Chitwan',
    content:
      'Security forces, provincial and local governments, and medical teams are continuing search, rescue and relief in the worst-hit districts of Rasuwa, Nuwakot, Dhading and Chitwan. Helicopters have been used to reach cut-off areas and hydropower project sites. The government has prioritised locating missing persons, including Nepali and foreign nationals, and providing urgent relief to survivors. Updated tallies will be published through official channels as verification progresses.',
    category: 'Emergency',
  },
  {
    title: 'Thousands rescued; hydropower workers among the missing',
    content:
      'Rescue figures have risen as teams pull survivors from flooded settlements and project sites. More than 4,450 people have been brought to safety according to the 29 August briefing. A large share of those still missing are linked to hydropower construction along the Bhote Koshi and Trishuli corridors. Hospitals and temporary shelters are supporting the injured and displaced. Families seeking information are advised to contact local administration and the national disaster hotline.',
    category: 'Emergency',
  },
  {
    title: 'Jhapa and Birtamode: stay alert, support verified relief only',
    content:
      'While the epicentre of the August 2026 disaster is in the central hills and river valleys, eastern districts including Jhapa are asked to remain prepared for secondary impacts and to support national relief through official banks and recognised organisations only. Birtamode Municipality and ward offices may open collection points for clothes, dry food and medicine. BirtaKhabar will publish verified local notices and emergency alerts as they are issued.',
    category: 'Local',
  },
  {
    title: 'What we know so far: cause still under investigation',
    content:
      'Authorities say the exact trigger of the 26 August Bhote Koshi surge is not yet fully determined. The flood damaged roads, bridges and hydropower infrastructure and swept material far downstream. The Ministry of Foreign Affairs has asked media to avoid unconfirmed casualty numbers. Confirmed public figures as of 29 August: 626 bodies recovered, about 2,400 missing, over 4,450 rescued. Always check NDRRMA and local government sources for the latest.',
    category: 'Emergency',
  },
  // ——— Local Birtamode / Jhapa ———
  {
    title: 'Heavy rain triggers landslide risk on Birtamode–Chandragadhi road',
    content:
      'The District Administration Office, Jhapa has urged drivers to avoid night travel on sections of the Birtamode–Chandragadhi corridor after continuous rainfall. Local police reported minor debris on the road near Charali. Residents in low-lying wards are advised to stay alert for further updates from BirtaKhabar and official channels.',
    category: 'Emergency',
  },
  {
    title: 'Birtamode Municipality announces free health camp this Saturday',
    content:
      'Birtamode Municipality Ward 5 will host a free health check-up camp at the community hall from 9 AM to 3 PM. Services include blood pressure, blood sugar, and basic eye screening. The camp is open to all residents; bring a citizenship or local ID card.',
    category: 'Local',
  },
  {
    title: 'Power cut scheduled in parts of Jhapa on Tuesday evening',
    content:
      'Nepal Electricity Authority (NEA) has announced a planned outage from 6 PM to 9 PM on Tuesday for maintenance of the 33 kV line feeding Birtamode and surrounding areas. Hospitals and critical services will rely on backup supply. NEA apologised for the inconvenience.',
    category: 'Local',
  },
  {
    title: 'Local representatives discuss road and waste management priorities',
    content:
      'Elected representatives from Birtamode held a coordination meeting on road improvement, waste collection routes, and monsoon preparedness. Priority was given to waterlogging near the main market and the ring-road sections used by school buses.',
    category: 'Politics',
  },
  {
    title: 'Youth club organises blood donation drive in Birtamode for flood relief',
    content:
      'Birtamode Youth Club, in coordination with the Red Cross, will organise a blood donation camp at the municipal ground on Sunday to support national hospital needs after the Bhote Koshi disaster. Donors aged 18–60 with valid ID are welcome. The drive also aims to restock the district blood bank.',
    category: 'Local',
  },
  {
    title: 'Mechi River water level watched after upstream rainfall',
    content:
      'Hydrology stations reported a moderate rise in Mechi River levels. Authorities said there is no immediate threat to Birtamode settlements, but riverside communities should follow official advisories. Updates will be posted as emergency alerts when severity increases.',
    category: 'Emergency',
  },
  {
    title: 'Inter-school football tournament kicks off in Jhapa',
    content:
      'The annual inter-school football tournament began at the Birtamode stadium with eight teams from Jhapa. Opening matches drew strong local support. Fixtures for the week are available on school notice boards and will be summarised on BirtaKhabar Sports.',
    category: 'Sports',
  },
  // ——— Business ———
  {
    title: 'New cold storage facility opens near Birtamode market',
    content:
      'A privately owned cold storage unit has opened near the main vegetable market, aimed at helping local farmers and traders reduce post-harvest losses during the monsoon season. Rental rates and booking details are available directly at the facility office.',
    category: 'Business',
  },
  {
    title: 'Local traders association calls for better road access to bus park',
    content:
      'The Birtamode Chamber of Commerce has written to the municipality requesting drainage and road repair near the bus park area, citing lost business during heavy rain. A response is expected before the next monsoon cycle.',
    category: 'Business',
  },
  {
    title: 'Digital payment adoption rising among small shops in Jhapa',
    content:
      'More small businesses in Birtamode are adopting QR-based digital payments as customers increasingly prefer cashless transactions. Local banks have offered free onboarding sessions for shopkeepers this month.',
    category: 'Business',
  },
  // ——— Education ———
  {
    title: 'Birtamode schools to reopen after flood-related closure',
    content:
      'Following a short closure as a precaution during the national flood emergency, schools across Birtamode and surrounding wards are set to resume regular classes. Parents are advised to check with individual schools for exact reopening dates.',
    category: 'Education',
  },
  {
    title: 'Scholarship applications open for local students',
    content:
      'The municipal education office has opened applications for merit and need-based scholarships for the upcoming academic year. Interested students should submit applications through their school administration before the deadline.',
    category: 'Education',
  },
  {
    title: 'Community library in Birtamode extends evening hours',
    content:
      'The local community library has extended its opening hours into the evening to support students preparing for upcoming exams. Free wifi and study space are available on a first-come basis.',
    category: 'Education',
  },
];

const alerts = [
  {
    title: 'NATIONAL: Bhote Koshi flood – search & rescue ongoing',
    description:
      'Govt update (29 Aug 2026): 626 bodies recovered, ~2,400 missing, 4,450+ rescued. Affected: Rasuwa, Nuwakot, Dhading, Chitwan. Rely only on official figures. Support verified relief channels.',
    severity: 'critical',
    area: 'Nepal (national)',
  },
  {
    title: 'Waterlogging near main market',
    description:
      'Knee-deep water reported on the lane beside Birtamode main market after heavy rain. Prefer alternate routes. Avoid parking on flooded stretches.',
    severity: 'high',
    area: 'Birtamode Ward 4–5',
  },
  {
    title: 'Short power interruption possible',
    description:
      'NEA maintenance may cause brief outages in selected feeders tonight between 8–10 PM. Keep devices charged if possible.',
    severity: 'medium',
    area: 'Birtamode',
  },
  {
    title: 'School buses delayed',
    description:
      'Morning school buses may run 15–20 minutes late due to slow traffic on the highway approach. Parents are requested to wait at designated stops.',
    severity: 'low',
    area: 'Birtamode & Charali',
  },
];

const businesses = [
  {
    name: 'Birtamode Medical Hall',
    phone: '023-540123',
    category: 'Health',
    address: 'Main Road, Birtamode',
    isFeatured: true,
  },
  {
    name: 'Mechi Hardware',
    phone: '9801234567',
    category: 'Hardware',
    address: 'Near Bus Park',
    isFeatured: false,
  },
  {
    name: 'Jhapa Tea House',
    phone: '9812345678',
    category: 'Restaurant',
    address: 'Ward 5',
    isFeatured: true,
  },
  {
    name: 'Sunrise Computer',
    phone: '9823456789',
    category: 'Electronics',
    address: 'Campus Road',
    isFeatured: false,
  },
  {
    name: 'Green Valley Agro',
    phone: '9834567890',
    category: 'Agriculture',
    address: 'Charali Road',
    isFeatured: false,
  },
  {
    name: 'Himal Cold Storage',
    phone: '9845678901',
    category: 'Business',
    address: 'Near Vegetable Market, Birtamode',
    isFeatured: true,
  },
  {
    name: 'Birtamode Coaching Center',
    phone: '9856789012',
    category: 'Education',
    address: 'Campus Road, Birtamode',
    isFeatured: false,
  },
];

async function seed() {
  console.log('Seeding BirtaKhabar Firestore...\n');

  for (const a of articles) {
    await db.collection('articles').add({
      ...a,
      likeCount: 0,
      commentCount: 0,
      authorName: 'BirtaKhabar Desk',
      timestamp: FieldValue.serverTimestamp(),
    });
    console.log('  + article:', a.title.slice(0, 55) + '…');
  }

  for (const al of alerts) {
    await db.collection('alerts').add({
      ...al,
      isActive: true,
      timestamp: FieldValue.serverTimestamp(),
    });
    console.log('  + alert:', al.title);
  }

  for (const b of businesses) {
    await db.collection('businesses').add(b);
    console.log('  + business:', b.name);
  }

  console.log('\nDone. Refresh the app.\n');
  process.exit(0);
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});