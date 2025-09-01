const admin = require('firebase-admin');
const serviceAccount = require('./service-account-key.json'); // You'll need to download this from Firebase Console

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'heartogether-d783e'
});

const db = admin.firestore();

const sampleUsers = [
  {
    uid: 'user1_sample',
    email: 'nadee@example.com',
    displayName: 'Nadee Silva',
    photoURL: '',
    age: 28,
    location: 'Colombo, Sri Lanka',
    bio: 'I love reading books and exploring new places. Looking for someone who shares my passion for adventure and meaningful conversations.',
    occupation: 'Software Engineer',
    interests: ['Reading', 'Travel', 'Photography', 'Cooking', 'Music'],
    gender: 'Female',
    hearingStatus: 'Hard of hearing',
    isProfileComplete: true,
    latitude: 6.9271,
    longitude: 79.8612,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user2_sample',
    email: 'kasun@example.com',
    displayName: 'Kasun Perera',
    photoURL: '',
    age: 32,
    location: 'Kandy, Sri Lanka',
    bio: 'Teacher by profession, artist by passion. I believe in the power of communication beyond words and love creating beautiful moments.',
    occupation: 'Teacher',
    interests: ['Art', 'Teaching', 'Nature', 'Sign Language', 'Movies'],
    gender: 'Male',
    hearingStatus: 'Deaf',
    isProfileComplete: true,
    latitude: 7.2906,
    longitude: 80.6337,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user3_sample',
    email: 'priya@example.com',
    displayName: 'Priya Rajapaksha',
    photoURL: '',
    age: 26,
    location: 'Galle, Sri Lanka',
    bio: 'Graphic designer who loves colors and creativity. I enjoy beach walks and am looking for someone to share life\'s beautiful moments with.',
    occupation: 'Graphic Designer',
    interests: ['Design', 'Beach', 'Yoga', 'Dancing', 'Coffee'],
    gender: 'Female',
    hearingStatus: 'Cochlear implant user',
    isProfileComplete: true,
    latitude: 6.0535,
    longitude: 80.2210,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user4_sample',
    email: 'saman@example.com',
    displayName: 'Saman Fernando',
    photoURL: '',
    age: 30,
    location: 'Negombo, Sri Lanka',
    bio: 'Entrepreneur with a passion for innovation. I love trying new cuisines and meeting new people. Family is very important to me.',
    occupation: 'Business Owner',
    interests: ['Business', 'Food', 'Family', 'Technology', 'Sports'],
    gender: 'Male',
    hearingStatus: 'Hard of hearing',
    isProfileComplete: true,
    latitude: 7.2083,
    longitude: 79.8358,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user5_sample',
    email: 'dilani@example.com',
    displayName: 'Dilani Wickramasinghe',
    photoURL: '',
    age: 29,
    location: 'Matara, Sri Lanka',
    bio: 'Nurse who cares deeply about helping others. I enjoy gardening and believe in building strong, supportive relationships.',
    occupation: 'Nurse',
    interests: ['Healthcare', 'Gardening', 'Volunteering', 'Reading', 'Meditation'],
    gender: 'Female',
    hearingStatus: 'Hearing',
    isProfileComplete: true,
    latitude: 5.9549,
    longitude: 80.5550,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user6_sample',
    email: 'ravi@example.com',
    displayName: 'Ravi Jayawardena',
    photoURL: '',
    age: 35,
    location: 'Jaffna, Sri Lanka',
    bio: 'Accountant with a love for numbers and precision. I enjoy cricket and spending time with family. Looking for a life partner who values honesty.',
    occupation: 'Accountant',
    interests: ['Cricket', 'Finance', 'Family Time', 'Movies', 'Travel'],
    gender: 'Male',
    hearingStatus: 'Deaf',
    isProfileComplete: true,
    latitude: 9.6615,
    longitude: 80.0255,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user7_sample',
    email: 'maya@example.com',
    displayName: 'Maya Gunasekara',
    photoURL: '',
    age: 27,
    location: 'Anuradhapura, Sri Lanka',
    bio: 'Veterinarian who loves animals and nature. I believe in kindness and compassion. Looking for someone who shares my love for animals.',
    occupation: 'Veterinarian',
    interests: ['Animals', 'Nature', 'Hiking', 'Photography', 'Volunteering'],
    gender: 'Female',
    hearingStatus: 'Hard of hearing',
    isProfileComplete: true,
    latitude: 8.3114,
    longitude: 80.4037,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user8_sample',
    email: 'chaminda@example.com',
    displayName: 'Chaminda Rathnayake',
    photoURL: '',
    age: 33,
    location: 'Kurunegala, Sri Lanka',
    bio: 'Mechanic who loves working with hands and fixing things. I enjoy fishing and outdoor activities. Family traditions are important to me.',
    occupation: 'Mechanic',
    interests: ['Mechanics', 'Fishing', 'Outdoors', 'Family', 'Music'],
    gender: 'Male',
    hearingStatus: 'Cochlear implant user',
    isProfileComplete: true,
    latitude: 7.4863,
    longitude: 80.3647,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user9_sample',
    email: 'amara@example.com',
    displayName: 'Amara Dissanayake',
    photoURL: '',
    age: 24,
    location: 'Colombo, Sri Lanka',
    bio: 'Marketing professional with a creative mind. I love dancing, painting, and exploring new cultures. Looking for someone who appreciates art and life.',
    occupation: 'Marketing Executive',
    interests: ['Marketing', 'Dancing', 'Painting', 'Culture', 'Travel'],
    gender: 'Female',
    hearingStatus: 'Hearing',
    isProfileComplete: true,
    latitude: 6.9271,
    longitude: 79.8612,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user10_sample',
    email: 'thilina@example.com',
    displayName: 'Thilina Bandara',
    photoURL: '',
    age: 31,
    location: 'Ratnapura, Sri Lanka',
    bio: 'Gem trader who appreciates the beauty in precious stones and life. I enjoy hiking in the mountains and value honest relationships.',
    occupation: 'Gem Trader',
    interests: ['Gems', 'Hiking', 'Mountains', 'Business', 'Nature'],
    gender: 'Male',
    hearingStatus: 'Hard of hearing',
    isProfileComplete: true,
    latitude: 6.6828,
    longitude: 80.4126,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user11_sample',
    email: 'sanduni@example.com',
    displayName: 'Sanduni Karunaratne',
    photoURL: '',
    age: 25,
    location: 'Badulla, Sri Lanka',
    bio: 'Pharmacist who believes in healing and helping others. I love reading mystery novels and cooking traditional Sri Lankan food.',
    occupation: 'Pharmacist',
    interests: ['Healthcare', 'Reading', 'Cooking', 'Mystery', 'Traditional Food'],
    gender: 'Female',
    hearingStatus: 'Deaf',
    isProfileComplete: true,
    latitude: 6.9934,
    longitude: 81.0550,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user12_sample',
    email: 'nuwan@example.com',
    displayName: 'Nuwan Senanayake',
    photoURL: '',
    age: 29,
    location: 'Polonnaruwa, Sri Lanka',
    bio: 'Archaeologist fascinated by ancient history and cultures. I enjoy exploring historical sites and sharing stories about the past.',
    occupation: 'Archaeologist',
    interests: ['History', 'Archaeology', 'Culture', 'Exploration', 'Storytelling'],
    gender: 'Male',
    hearingStatus: 'Cochlear implant user',
    isProfileComplete: true,
    latitude: 7.9403,
    longitude: 81.0188,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user13_sample',
    email: 'ishara@example.com',
    displayName: 'Ishara Mendis',
    photoURL: '',
    age: 26,
    location: 'Trincomalee, Sri Lanka',
    bio: 'Marine biologist passionate about ocean conservation. I love diving, swimming, and protecting marine life. Seeking someone who cares about the environment.',
    occupation: 'Marine Biologist',
    interests: ['Marine Biology', 'Diving', 'Swimming', 'Conservation', 'Environment'],
    gender: 'Female',
    hearingStatus: 'Hard of hearing',
    isProfileComplete: true,
    latitude: 8.5874,
    longitude: 81.2152,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user14_sample',
    email: 'lakshan@example.com',
    displayName: 'Lakshan Wijesinghe',
    photoURL: '',
    age: 34,
    location: 'Hambantota, Sri Lanka',
    bio: 'Civil engineer who builds bridges and connections. I enjoy cricket, spending time with family, and working on community projects.',
    occupation: 'Civil Engineer',
    interests: ['Engineering', 'Cricket', 'Family', 'Community', 'Construction'],
    gender: 'Male',
    hearingStatus: 'Hearing',
    isProfileComplete: true,
    latitude: 6.1241,
    longitude: 81.1185,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  },
  {
    uid: 'user15_sample',
    email: 'nayomi@example.com',
    displayName: 'Nayomi Rajapakse',
    photoURL: '',
    age: 28,
    location: 'Puttalam, Sri Lanka',
    bio: 'Fashion designer who creates beautiful clothing and believes in self-expression. I love colors, fabrics, and making people feel confident.',
    occupation: 'Fashion Designer',
    interests: ['Fashion', 'Design', 'Colors', 'Creativity', 'Confidence'],
    gender: 'Female',
    hearingStatus: 'Deaf',
    isProfileComplete: true,
    latitude: 8.0362,
    longitude: 79.8283,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp()
  }
];

async function populateUsers() {
  console.log('Starting to populate sample users...');
  
  const batch = db.batch();
  
  sampleUsers.forEach(user => {
    const userRef = db.collection('users').doc(user.uid);
    batch.set(userRef, user);
  });
  
  try {
    await batch.commit();
    console.log('Successfully populated sample users!');
    
    // Also create some sample matches and likes
    await createSampleInteractions();
    
  } catch (error) {
    console.error('Error populating users:', error);
  }
}

async function createSampleInteractions() {
  console.log('Creating sample interactions...');
  
  // Create some likes
  const likesData = [
    {
      uid: 'user1_sample',
      likedUsers: ['user2_sample', 'user4_sample'],
      superLikedUsers: ['user2_sample'],
      skippedUsers: ['user6_sample']
    },
    {
      uid: 'user2_sample',
      likedUsers: ['user1_sample', 'user3_sample', 'user7_sample'],
      superLikedUsers: [],
      skippedUsers: ['user8_sample']
    },
    {
      uid: 'user3_sample',
      likedUsers: ['user4_sample', 'user5_sample'],
      superLikedUsers: ['user4_sample'],
      skippedUsers: ['user1_sample']
    }
  ];
  
  const likesBatch = db.batch();
  likesData.forEach(like => {
    const likesRef = db.collection('likes').doc(like.uid);
    likesBatch.set(likesRef, {
      ...like,
      updatedAt: admin.firestore.FieldValue.serverTimestamp()
    });
  });
  
  await likesBatch.commit();
  
  // Create matches (mutual likes)
  const matchesData = [
    {
      matchId: 'user1_sample_user2_sample',
      users: ['user1_sample', 'user2_sample'],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      isActive: true,
      isSuperMatch: true
    }
  ];
  
  const matchesBatch = db.batch();
  matchesData.forEach(match => {
    const matchRef = db.collection('matches').doc(match.matchId);
    matchesBatch.set(matchRef, match);
  });
  
  await matchesBatch.commit();
  
  console.log('Sample interactions created successfully!');
}

// Run the population script
populateUsers().then(() => {
  console.log('All sample data populated successfully!');
  process.exit(0);
}).catch(error => {
  console.error('Error:', error);
  process.exit(1);
});
