const admin = require('firebase-admin');

// Initialize Firebase Admin
if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.applicationDefault(),
    projectId: 'heartogether-d783e'
  });
}

const db = admin.firestore();

async function checkDatabase() {
  try {
    console.log('🔍 Checking Firebase Database...\n');
    
    // Check users collection
    const usersSnapshot = await db.collection('users').get();
    console.log(`👥 Users Collection: ${usersSnapshot.size} documents`);
    
    usersSnapshot.forEach(doc => {
      const data = doc.data();
      console.log(`  - ${doc.id}: ${data.displayName || 'No name'} (${data.email || 'No email'})`);
    });
    
    console.log('\n');
    
    // Check likes collection
    const likesSnapshot = await db.collection('likes').get();
    console.log(`💕 Likes Collection: ${likesSnapshot.size} documents`);
    
    // Check skips collection
    const skipsSnapshot = await db.collection('skips').get();
    console.log(`⏭️ Skips Collection: ${skipsSnapshot.size} documents`);
    
    // Check matches collection
    const matchesSnapshot = await db.collection('matches').get();
    console.log(`🔥 Matches Collection: ${matchesSnapshot.size} documents`);
    
    console.log('\n✅ Database check complete!');
    
  } catch (error) {
    console.error('❌ Error checking database:', error);
  }
}

checkDatabase();
