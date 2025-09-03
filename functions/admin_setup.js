const admin = require('firebase-admin');

// Initialize Firebase Admin SDK
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

async function createAdminUser(email, displayName) {
  try {
    // Create admin user in Firebase Auth
    const userRecord = await admin.auth().createUser({
      email: email,
      displayName: displayName,
      password: 'AdminPassword123!', // Should be changed on first login
    });

    // Add admin document to Firestore
    await db.collection('admins').doc(userRecord.uid).set({
      uid: userRecord.uid,
      email: email,
      displayName: displayName,
      role: 'admin',
      isActive: true,
      permissions: {
        users: true,
        matches: true,
        posts: true,
        reports: true,
        analytics: true,
        settings: true,
      },
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      lastLoginAt: null,
    });

    console.log(`Admin user created successfully: ${email}`);
    console.log(`UID: ${userRecord.uid}`);
    console.log('Default password: AdminPassword123! (please change on first login)');
    
    return userRecord;
  } catch (error) {
    console.error('Error creating admin user:', error);
    throw error;
  }
}

async function setupAdminCollections() {
  try {
    // Create sample admin analytics document
    await db.collection('analytics').doc('dashboard').set({
      totalUsers: 0,
      activeUsers: 0,
      totalMatches: 0,
      totalPosts: 0,
      totalReports: 0,
      newUsersToday: 0,
      newMatchesToday: 0,
      demographics: {},
      lastUpdated: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log('Admin collections setup completed');
  } catch (error) {
    console.error('Error setting up admin collections:', error);
    throw error;
  }
}

// Export functions for use in other scripts
module.exports = {
  createAdminUser,
  setupAdminCollections,
};

// Run setup if this file is executed directly
if (require.main === module) {
  const email = process.argv[2];
  const displayName = process.argv[3] || 'Admin User';
  
  if (!email) {
    console.error('Usage: node admin_setup.js <admin_email> [display_name]');
    process.exit(1);
  }
  
  async function main() {
    try {
      await setupAdminCollections();
      await createAdminUser(email, displayName);
      console.log('Admin setup completed successfully!');
    } catch (error) {
      console.error('Admin setup failed:', error);
      process.exit(1);
    }
  }
  
  main();
}
