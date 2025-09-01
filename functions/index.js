const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// Cloud Function to handle user matching
exports.findMatches = functions.firestore
  .document('users/{userId}')
  .onWrite(async (change, context) => {
    const userId = context.params.userId;
    const userData = change.after.data();
    
    if (!userData) return null;
    
    try {
      // Simple matching logic based on preferences
      const preferences = userData.preferences || {};
      const userAge = userData.age || 25;
      const userLocation = userData.location || '';
      const userHearingLevel = userData.hearingLevel || 'moderate';
      
      // Query potential matches
      const matchesQuery = admin.firestore()
        .collection('profiles')
        .where('age', '>=', preferences.ageMin || 18)
        .where('age', '<=', preferences.ageMax || 50)
        .limit(10);
      
      const matchesSnapshot = await matchesQuery.get();
      const matches = [];
      
      matchesSnapshot.forEach(doc => {
        if (doc.id !== userId) {
          matches.push({
            id: doc.id,
            ...doc.data(),
            compatibility: calculateCompatibility(userData, doc.data())
          });
        }
      });
      
      // Sort by compatibility score
      matches.sort((a, b) => b.compatibility - a.compatibility);
      
      // Update user's matches
      await admin.firestore()
        .collection('matches')
        .doc(userId)
        .set({
          suggestions: matches.slice(0, 5),
          updatedAt: admin.firestore.FieldValue.serverTimestamp()
        });
      
      console.log(`Updated matches for user ${userId}`);
      return null;
      
    } catch (error) {
      console.error('Error finding matches:', error);
      return null;
    }
  });

// Simple compatibility calculation
function calculateCompatibility(user1, user2) {
  let score = 0;
  
  // Age compatibility (closer ages get higher score)
  const ageDiff = Math.abs((user1.age || 25) - (user2.age || 25));
  score += Math.max(0, 10 - ageDiff);
  
  // Location compatibility
  if (user1.location === user2.location) {
    score += 15;
  }
  
  // Hearing level compatibility
  if (user1.hearingLevel === user2.hearingLevel) {
    score += 10;
  }
  
  // Language compatibility
  const user1Languages = user1.languages || ['en'];
  const user2Languages = user2.languages || ['en'];
  const commonLanguages = user1Languages.filter(lang => user2Languages.includes(lang));
  score += commonLanguages.length * 5;
  
  return Math.min(100, score);
}

// Cloud Function to handle new message notifications
exports.sendMessageNotification = functions.firestore
  .document('conversations/{conversationId}/messages/{messageId}')
  .onCreate(async (snap, context) => {
    const messageData = snap.data();
    const conversationId = context.params.conversationId;
    
    try {
      // Get conversation data
      const conversationDoc = await admin.firestore()
        .collection('conversations')
        .doc(conversationId)
        .get();
      
      if (!conversationDoc.exists) return null;
      
      const conversationData = conversationDoc.data();
      const members = conversationData.members || [];
      const senderId = messageData.senderId;
      
      // Find recipient
      const recipientId = members.find(id => id !== senderId);
      if (!recipientId) return null;
      
      // Get recipient's FCM token
      const recipientDoc = await admin.firestore()
        .collection('users')
        .doc(recipientId)
        .get();
      
      if (!recipientDoc.exists) return null;
      
      const recipientData = recipientDoc.data();
      const fcmToken = recipientData.fcmToken;
      
      if (!fcmToken) return null;
      
      // Send notification
      const payload = {
        notification: {
          title: 'New Message',
          body: messageData.text || 'You received a new message',
          icon: 'default'
        },
        data: {
          conversationId: conversationId,
          senderId: senderId,
          type: 'message'
        }
      };
      
      await admin.messaging().sendToDevice(fcmToken, payload);
      console.log(`Notification sent to ${recipientId}`);
      
      return null;
      
    } catch (error) {
      console.error('Error sending notification:', error);
      return null;
    }
  });

// Cloud Function to moderate content
exports.moderateContent = functions.firestore
  .document('community_posts/{postId}')
  .onCreate(async (snap, context) => {
    const postData = snap.data();
    const postId = context.params.postId;
    
    try {
      // Simple content moderation (in production, use ML APIs)
      const inappropriateWords = ['spam', 'scam', 'fake', 'inappropriate'];
      const title = (postData.title || '').toLowerCase();
      const body = (postData.body || '').toLowerCase();
      
      const hasInappropriateContent = inappropriateWords.some(word => 
        title.includes(word) || body.includes(word)
      );
      
      if (hasInappropriateContent) {
        // Flag for review
        await admin.firestore()
          .collection('reports')
          .add({
            type: 'post',
            targetId: postId,
            reason: 'Automated content filter',
            status: 'pending',
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            automated: true
          });
        
        // Hide post temporarily
        await snap.ref.update({
          status: 'under_review',
          flagged: true
        });
        
        console.log(`Post ${postId} flagged for review`);
      }
      
      return null;
      
    } catch (error) {
      console.error('Error moderating content:', error);
      return null;
    }
  });
