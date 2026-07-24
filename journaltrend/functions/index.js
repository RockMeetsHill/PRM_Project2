const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendCampaignNotification = functions.database.ref("/campaigns/{pushId}")
  .onCreate(async (snapshot, context) => {
    const campaignData = snapshot.val();

    if (!campaignData || !campaignData.title || !campaignData.body) {
      console.log("Invalid campaign data", campaignData);
      return null;
    }

    const payload = {
      notification: {
        title: campaignData.title,
        body: campaignData.body,
      },
      topic: "all_users",
    };

    try {
      console.log(`Sending campaign to all_users...`);
      const response = await admin.messaging().send(payload);
      console.log("Successfully sent message:", response);

      // Update the campaign status in the Realtime Database
      return snapshot.ref.update({
        status: "Sent Successfully",
      });
    } catch (error) {
      console.error("Error sending message:", error);
      
      // Update the campaign status with the error
      return snapshot.ref.update({
        status: `Error: ${error.message}`,
      });
    }
  });
