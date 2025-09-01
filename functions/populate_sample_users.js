const admin = require('firebase-admin');

// Initialize Firebase Admin SDK
if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.applicationDefault(),
  });
}

const db = admin.firestore();

const sampleUsers = [
  {
    uid: 'sample_user_1',
    email: 'nadee@example.com',
    displayName: 'Nadee Silva',
    photoURL: '',
    age: 28,
    location: 'Colombo, Sri Lanka',
    bio: 'Love traveling and meeting new people. Looking for someone genuine and caring.',
    occupation: 'Software Engineer',
    interests: ['Technology', 'Travel', 'Photography', 'Music'],
    gender: 'Female',
    hearingStatus: 'Hard of Hearing',
    isProfileComplete: true,
    latitude: 6.9271,
    longitude: 79.8612,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    uid: 'sample_user_2',
    email: 'kasun@example.com',
    displayName: 'Kasun Perera',
    photoURL: '',
    age: 32,
    location: 'Kandy, Sri Lanka',
    bio: 'Artist and nature lover. Passionate about creating meaningful connections.',
    occupation: 'Graphic Designer',
    interests: ['Art', 'Nature', 'Hiking', 'Reading'],
    gender: 'Male',
    hearingStatus: 'Deaf',
    isProfileComplete: true,
    latitude: 7.2906,
    longitude: 80.6337,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    uid: 'sample_user_3',
    email: 'priya@example.com',
    displayName: 'Priya Rajesh',
    photoURL: '',
    age: 26,
    location: 'Jaffna, Sri Lanka',
    bio: 'Teacher who loves helping others. Looking for someone with a kind heart.',
    occupation: 'Teacher',
    interests: ['Education', 'Books', 'Cooking', 'Dancing'],
    gender: 'Female',
    hearingStatus: 'Cochlear Implant User',
    isProfileComplete: true,
    latitude: 9.6615,
    longitude: 80.0255,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    uid: 'sample_user_4',
    email: 'saman@example.com',
    displayName: 'Saman Fernando',
    photoURL: '',
    age: 35,
    location: 'Galle, Sri Lanka',
    bio: 'Business owner with a passion for life. Seeking a genuine partnership.',
    occupation: 'Business Owner',
    interests: ['Business', 'Sports', 'Movies', 'Travel'],
    gender: 'Male',
    hearingStatus: 'Hard of Hearing',
    isProfileComplete: true,
    latitude: 6.0329,
    longitude: 80.2168,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    uid: 'sample_user_5',
    email: 'dilani@example.com',
    displayName: 'Dilani Wickramasinghe',
    photoURL: '',
    age: 29,
    location: 'Negombo, Sri Lanka',
    bio: 'Healthcare professional who cares deeply about helping others.',
    occupation: 'Nurse',
    interests: ['Healthcare', 'Fitness', 'Yoga', 'Meditation'],
    gender: 'Female',
    hearingStatus: 'Hearing',
    isProfileComplete: true,
    latitude: 7.2083,
    longitude: 79.8358,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  },
  {
    uid: 'sample_user_6',
    email: 'ravi@example.com',
    displayName: 'Ravi Kumar',
    photoURL: '',
    age: 31,
    location: 'Batticaloa, Sri Lanka',
    bio: 'Engineer with a love for innovation and technology.',
    occupation: 'Civil Engineer',
    interests: ['Engineering', 'Technology', 'Cricket', 'Music'],
    gender: 'Male',
    hearingStatus: 'Deaf',
    isProfileComplete: true,
    latitude: 7.7102,
    longitude: 81.7088,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  }
];

async function populateSampleUsers() {
  console.log('Starting to populate sample users...');
  
  try {
    const batch = db.batch();
    
    for (const user of sampleUsers) {
      const userRef = db.collection('users').doc(user.uid);
      batch.set(userRef, user);
      console.log(`Added user: ${user.displayName}`);
    }
    
    await batch.commit();
    console.log('Successfully populated sample users!');
    
    // Verify the data was added
    const usersSnapshot = await db.collection('users').get();
    console.log(`Total users in database: ${usersSnapshot.size}`);
    
  } catch (error) {
    console.error('Error populating sample users:', error);
  }
}

// Run the function
populateSampleUsers().then(() => {
  console.log('Sample user population completed');
  process.exit(0);
}).catch((error) => {
  console.error('Failed to populate sample users:', error);
  process.exit(1);
});
