const { getApps, initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");

if (getApps().length === 0) initializeApp();

async function main() {
  const auth = getAuth();
  let pageToken;
  let updated = 0;

  do {
    const page = await auth.listUsers(1000, pageToken);
    for (const user of page.users) {
      if (user.customClaims?.role === "authenticated") continue;
      await auth.setCustomUserClaims(user.uid, {
        ...user.customClaims,
        role: "authenticated"
      });
      updated++;
    }
    pageToken = page.pageToken;
  } while (pageToken);

  console.log(`Claim role=authenticated ajoute a ${updated} compte(s).`);
}

main().catch(error => {
  console.error("Impossible de mettre a jour les claims Firebase :", error);
  process.exitCode = 1;
});
