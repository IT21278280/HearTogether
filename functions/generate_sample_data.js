const admin = require('firebase-admin');

// Initialize Firebase Admin
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

// Sample data generators
// Enhanced sample data generators
const generateUsers = async (count = 150) => {
  const firstNames = ['Sarah', 'Michael', 'Emma', 'David', 'Lisa', 'James', 'Maria', 'Robert', 'Jennifer', 'William', 'Ashley', 'Christopher', 'Jessica', 'Matthew', 'Amanda', 'Joshua', 'Stephanie', 'Daniel', 'Nicole', 'Anthony'];
  const lastNames = ['Johnson', 'Chen', 'Rodriguez', 'Kim', 'Thompson', 'Garcia', 'Martinez', 'Brown', 'Davis', 'Wilson', 'Moore', 'Taylor', 'Anderson', 'Thomas', 'Jackson', 'White', 'Harris', 'Martin', 'Lee', 'Clark'];
  const locations = ['New York, NY', 'Los Angeles, CA', 'Chicago, IL', 'Houston, TX', 'Phoenix, AZ', 'Philadelphia, PA', 'San Antonio, TX', 'San Diego, CA', 'Dallas, TX', 'San Jose, CA'];
  const hearingStatuses = ['normal', 'mild_loss', 'moderate_loss', 'severe_loss', 'profound_loss', 'cochlear_implant'];
  const genders = ['male', 'female', 'non_binary', 'prefer_not_to_say'];
  const interests = ['music', 'sports', 'reading', 'cooking', 'travel', 'photography', 'art', 'technology', 'fitness', 'movies', 'gaming', 'dancing', 'hiking', 'yoga', 'meditation', 'asl', 'deaf_culture'];
  const occupations = ['Software Engineer', 'Teacher', 'Designer', 'Doctor', 'Nurse', 'Artist', 'Writer', 'Manager', 'Student', 'Consultant'];

  const batch = db.batch();
  const userIds = [];

  for (let i = 0; i < count; i++) {
    const userRef = db.collection('users').doc();
    const firstName = firstNames[Math.floor(Math.random() * firstNames.length)];
    const lastName = lastNames[Math.floor(Math.random() * lastNames.length)];
    const createdDaysAgo = Math.floor(Math.random() * 365);
    const lastLoginDaysAgo = Math.floor(Math.random() * 30);
    
    const userData = {
      displayName: `${firstName} ${lastName}`,
      email: `${firstName.toLowerCase()}.${lastName.toLowerCase()}${i}@example.com`,
      age: Math.floor(Math.random() * 50) + 18,
      gender: genders[Math.floor(Math.random() * genders.length)],
      hearingStatus: hearingStatuses[Math.floor(Math.random() * hearingStatuses.length)],
      location: locations[Math.floor(Math.random() * locations.length)],
      occupation: occupations[Math.floor(Math.random() * occupations.length)],
      interests: interests.sort(() => 0.5 - Math.random()).slice(0, Math.floor(Math.random() * 5) + 2),
      bio: `Hi! I'm ${firstName}. ${['Love connecting with new people!', 'Passionate about life and making friends.', 'Looking for meaningful connections.', 'Enjoy deep conversations and shared experiences.', 'Always excited to meet fellow community members!'][Math.floor(Math.random() * 5)]}`,
      isActive: Math.random() > 0.1,
      isVerified: Math.random() > 0.2,
      profileComplete: Math.random() > 0.05,
      photoURL: Math.random() > 0.2 ? `https://picsum.photos/200/200?random=${i}` : null,
      coordinates: {
        latitude: (Math.random() - 0.5) * 180,
        longitude: (Math.random() - 0.5) * 360,
      },
      reportCount: Math.floor(Math.random() * 3),
      matchCount: Math.floor(Math.random() * 10),
      postCount: Math.floor(Math.random() * 15),
      createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - createdDaysAgo * 24 * 60 * 60 * 1000)),
      lastLoginAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - lastLoginDaysAgo * 24 * 60 * 60 * 1000)),
    };
    
    batch.set(userRef, userData);
    userIds.push(userRef.id);
  }
  
  await batch.commit();
  console.log(`Generated ${count} users`);
  return userIds;
};

const generatePosts = async (userIds, count = 80) => {
  const postContents = [
    'Just discovered this amazing ASL poetry performance! The visual storytelling was incredible. Anyone else into ASL poetry?',
    'Working on a new design project focused on accessibility. Would love feedback from the community!',
    'Teaching my students about deaf culture today. So proud to share our community\'s rich history!',
    'Had the most wonderful conversation today about inclusive technology. The future looks bright!',
    'Sharing some tips for better communication in mixed hearing environments.',
    'Beautiful sunset today! Sometimes the visual world speaks louder than words.',
    'Just finished reading an incredible book about deaf history. Highly recommend!',
    'Looking for recommendations for accessible apps and tools. What are your favorites?',
    'Attended an amazing deaf community event today. The sense of belonging was incredible!',
    'Working on improving sign language recognition technology. Exciting progress!',
    'Coffee shop visit turned into an impromptu ASL lesson for curious hearing customers!',
    'Proud moment: my hearing colleague learned basic signs to communicate better with our team.',
  ];
  
  const tags = [
    ['ASL', 'Poetry', 'Art'],
    ['Design', 'Accessibility', 'Feedback'],
    ['Education', 'Deaf Culture', 'Teaching'],
    ['Technology', 'Inclusion', 'Future'],
    ['Communication', 'Tips', 'Community'],
    ['Photography', 'Nature', 'Visual'],
    ['Books', 'History', 'Recommendation'],
    ['Apps', 'Technology', 'Accessibility'],
    ['Events', 'Community', 'Belonging'],
    ['Technology', 'Innovation', 'ASL'],
    ['Education', 'ASL', 'Community'],
    ['Workplace', 'Inclusion', 'ASL'],
  ];

  const batch = db.batch();
  
  for (let i = 0; i < count; i++) {
    const postRef = db.collection('community_posts').doc();
    const authorId = userIds[Math.floor(Math.random() * userIds.length)];
    const contentIndex = Math.floor(Math.random() * postContents.length);
    const createdDaysAgo = Math.floor(Math.random() * 90);
    
    const postData = {
      authorId,
      content: postContents[contentIndex],
      type: 'text',
      status: Math.random() > 0.1 ? 'published' : 'draft',
      isActive: Math.random() > 0.05,
      isReported: Math.random() < 0.08,
      likesCount: Math.floor(Math.random() * 50),
      commentsCount: Math.floor(Math.random() * 20),
      sharesCount: Math.floor(Math.random() * 10),
      tags: tags[contentIndex] || [],
      createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - createdDaysAgo * 24 * 60 * 60 * 1000)),
      updatedAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - createdDaysAgo * 24 * 60 * 60 * 1000)),
    };
    
    batch.set(postRef, postData);
  }
  
  await batch.commit();
  console.log(`Generated ${count} posts`);
};

const generateMatches = async (userIds, count = 60) => {
  const statuses = ['matched', 'pending', 'rejected', 'expired'];
  const batch = db.batch();
  
  for (let i = 0; i < count; i++) {
    const matchRef = db.collection('matches').doc();
    const user1Id = userIds[Math.floor(Math.random() * userIds.length)];
    let user2Id = userIds[Math.floor(Math.random() * userIds.length)];
    
    // Ensure different users
    while (user2Id === user1Id) {
      user2Id = userIds[Math.floor(Math.random() * userIds.length)];
    }
    
    const createdDaysAgo = Math.floor(Math.random() * 180);
    
    const matchData = {
      user1Id,
      user2Id,
      status: statuses[Math.floor(Math.random() * statuses.length)],
      isReported: Math.random() < 0.05,
      compatibility: Math.floor(Math.random() * 40) + 60, // 60-100%
      participants: [user1Id, user2Id],
      createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - createdDaysAgo * 24 * 60 * 60 * 1000)),
    };
    
    batch.set(matchRef, matchData);
  }
  
  await batch.commit();
  console.log(`Generated ${count} matches`);
};

const generateReports = async (userIds, count = 25) => {
  const reasons = ['Inappropriate behavior', 'Spam', 'Harassment', 'Fake profile', 'Offensive content', 'Scam attempt'];
  const types = ['user', 'post', 'match'];
  const statuses = ['pending', 'under_review', 'resolved', 'dismissed'];
  const batch = db.batch();
  
  for (let i = 0; i < count; i++) {
    const reportRef = db.collection('reports').doc();
    const reporterId = userIds[Math.floor(Math.random() * userIds.length)];
    let reportedUserId = userIds[Math.floor(Math.random() * userIds.length)];
    
    // Ensure different users
    while (reportedUserId === reporterId) {
      reportedUserId = userIds[Math.floor(Math.random() * userIds.length)];
    }
    
    const createdDaysAgo = Math.floor(Math.random() * 60);
    const reason = reasons[Math.floor(Math.random() * reasons.length)];
    
    const reportData = {
      reporterId,
      reportedUserId,
      reason,
      description: `Report for ${reason.toLowerCase()}. ${['Detailed investigation needed.', 'Multiple users have complained.', 'Clear violation of community guidelines.', 'Requires immediate attention.'][Math.floor(Math.random() * 4)]}`,
      type: types[Math.floor(Math.random() * types.length)],
      status: statuses[Math.floor(Math.random() * statuses.length)],
      priority: ['low', 'medium', 'high'][Math.floor(Math.random() * 3)],
      adminNotes: Math.random() > 0.5 ? 'Under investigation by admin team.' : null,
      actionTaken: Math.random() > 0.7 ? ['Warning issued', 'Content removed', 'User suspended'][Math.floor(Math.random() * 3)] : null,
      createdAt: admin.firestore.Timestamp.fromDate(new Date(Date.now() - createdDaysAgo * 24 * 60 * 60 * 1000)),
    };
    
    batch.set(reportRef, reportData);
  }
  
  await batch.commit();
  console.log(`Generated ${count} reports`);
};

async function generateSampleData() {
  try {
    console.log('🚀 Starting comprehensive sample data generation...');

    // Generate users first
    console.log('📝 Creating sample users...');
    const userIds = await generateUsers(150);

    // Generate posts
    console.log('📝 Creating sample posts...');
    await generatePosts(userIds, 80);

    // Generate matches
    console.log('📝 Creating sample matches...');
    await generateMatches(userIds, 60);

    // Generate reports
    console.log('📝 Creating sample reports...');
    await generateReports(userIds, 25);

    console.log('🎉 Sample data generation completed successfully!');
    console.log(`📊 Generated:`);
    console.log(`   - 150 users`);
    console.log(`   - 80 posts`);
    console.log(`   - 60 matches`);
    console.log(`   - 25 reports`);

  } catch (error) {
    console.error('❌ Error generating sample data:', error);
    throw error;
  }
}

// Export for use in other functions
module.exports = { generateSampleData };

// Run if called directly
if (require.main === module) {
  generateSampleData()
    .then(() => {
      console.log('✅ Sample data generation completed');
      process.exit(0);
    })
    .catch((error) => {
      console.error('❌ Sample data generation failed:', error);
      process.exit(1);
    });
}
