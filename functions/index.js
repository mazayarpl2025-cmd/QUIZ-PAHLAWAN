const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

const ADMIN_EMAILS = [
  "mazayaannabidah@gmail.com",
  "mazayarpl2025@gmail.com",
];

async function isAdminUser(uid, email) {
  if (ADMIN_EMAILS.includes(email || "")) return true;
  const snap = await admin.firestore().collection("users").doc(uid).get();
  if (!snap.exists) return false;
  const data = snap.data() || {};
  return data.role === "admin" || data.isAdmin === true;
}

// Function to set admin claim for mazayarpl2025@gmail.com
// Run this once to set up the admin
exports.setAdminClaim = functions.https.onRequest(async (req, res) => {
  try {
    const email = "mazayarpl2025@gmail.com";
    const user = await admin.auth().getUserByEmail(email);
    
    // Set custom claim
    await admin.auth().setCustomUserClaims(user.uid, {admin: true});
    
    res.status(200).send(`✅ Admin claim added for ${email}`);
  } catch (error) {
    console.error("Error setting admin claim:", error);
    res.status(500).send(`❌ Error: ${error.message}`);
  }
});

// Tukar ID token dari Flutter app → custom token untuk admin web.
exports.createAdminWebToken = functions.https.onCall(async (data) => {
  const idToken = data?.idToken;
  if (!idToken || typeof idToken !== "string") {
    throw new functions.https.HttpsError(
        "invalid-argument",
        "idToken wajib diisi",
    );
  }

  let decoded;
  try {
    decoded = await admin.auth().verifyIdToken(idToken);
  } catch (error) {
    throw new functions.https.HttpsError(
        "unauthenticated",
        "Token login tidak valid atau sudah kedaluwarsa",
    );
  }

  const adminOk = await isAdminUser(decoded.uid, decoded.email || "");
  if (!adminOk) {
    throw new functions.https.HttpsError(
        "permission-denied",
        "Akun ini bukan admin",
    );
  }

  const customToken = await admin.auth().createCustomToken(decoded.uid);
  return {customToken};
});

// Function to check if current user is admin (for testing)
exports.checkAdmin = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Must be logged in");
  }
  
  const isAdmin = context.auth.token.admin === true;
  return {isAdmin: isAdmin};
});

// Function to get all users (admin only)
exports.getAllUsers = functions.https.onCall(async (data, context) => {
  // Check if user is admin
  if (!context.auth || context.auth.token.admin !== true) {
    throw new functions.https.HttpsError("permission-denied", "Admin access required");
  }
  
  const listUsers = await admin.auth().listUsers(100);
  return {users: listUsers.users.map(user => ({
    email: user.email,
    uid: user.uid,
    admin: user.customClaims?.admin || false
  }))};
});