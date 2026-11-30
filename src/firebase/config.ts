/**
 * Billet 22 - Configuration Firebase. Console Firebase > Parametres du projet >
 * Vos applications > Web (</>) : coller ici les valeurs affichees.
 */
export const firebaseConfig = {
  apiKey:            "AIzaSyBjsgspqgzkeus1hGzjumu0FhOFSXDTy4M",
  authDomain:        "examoutilmarie.firebaseapp.com",
  projectId:         "examoutilmarie",
  storageBucket:     "examoutilmarie.firebasestorage.app",
  messagingSenderId: "277498736654",
  appId:             "1:277498736654:web:f93639a5e084b993490c5f"
};

/** Faux tant que la configuration est vide : l'application reste alors 100 % locale. */
export function isFirebaseConfigured(): boolean {
  return firebaseConfig.apiKey !== "";
}
