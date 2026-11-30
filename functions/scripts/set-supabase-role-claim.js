const { getApps, initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");

if (getApps().length === 0) initializeApp({ projectId: "examoutilmarie" });

async function main() {
  const uid = process.argv[2];
  if (!uid) {
    throw new Error("Usage: npm run set-supabase-role-claim -- <firebase-user-uid>");
  }

  const auth = getAuth();
  const user = await auth.getUser(uid);
  await auth.setCustomUserClaims(uid, {
    ...user.customClaims,
    role: "authenticated"
  });

  console.log(`Claim role=authenticated ajoute au compte ${uid}.`);
}

main().catch(error => {
  console.error("Impossible de mettre a jour le claim Firebase :", error);
  process.exitCode = 1;
});
