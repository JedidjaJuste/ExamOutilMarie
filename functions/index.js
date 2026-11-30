const { getApps, initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { logger } = require("firebase-functions");
const functions = require("firebase-functions/v1");

if (getApps().length === 0) initializeApp();

/** Gives new Firebase users the Postgres role required by Supabase Third-Party Auth. */
exports.setSupabaseRoleOnUserCreated = functions.auth.user().onCreate(async user => {
  try {
    await getAuth().setCustomUserClaims(user.uid, {
      ...user.customClaims,
      role: "authenticated"
    });
    logger.info("Supabase role claim assigned", { uid: user.uid });
  } catch (error) {
    logger.error("Could not assign Supabase role claim", { uid: user.uid, error });
    throw error;
  }
});
