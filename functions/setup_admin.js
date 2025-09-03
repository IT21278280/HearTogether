const admin = require('firebase-admin');

// Initialize Firebase Admin
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

async function setupAdmin() {
  try {
    console.log('🔧 Setting up admin user...');
    
    // Create admin user
    const adminData = {
      email: 'admin@heartogether.com',
      displayName: 'HearTogether Admin',
      role: 'admin',
      isActive: true,
      permissions: ['users', 'matches', 'posts', 'reports', 'analytics', 'settings'],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    
    // Use a fixed admin UID for consistency
    const adminUid = 'admin_heartogether_001';
    
    await db.collection('admins').doc(adminUid).set(adminData);
    console.log(`✅ Admin user created with UID: ${adminUid}`);
    
    console.log('🎉 Admin setup completed successfully!');
    
  } catch (error) {
    console.error('❌ Error setting up admin:', error);
    throw error;
  }
}

// Export for use in other functions
module.exports = { setupAdmin };

// Run if called directly
if (require.main === module) {
  setupAdmin()
    .then(() => {
      console.log('✅ Admin setup completed');
      process.exit(0);
    })
    .catch((error) => {
      console.error('❌ Admin setup failed:', error);
      process.exit(1);
    });
}
