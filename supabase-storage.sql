-- =====================================================================================
-- Billet 31 - Politiques de stockage Supabase (l'equivalent, chez Supabase, de storage.rules)
-- A executer dans : Supabase Dashboard > SQL Editor > Run
-- =====================================================================================
--
-- A executer dans Supabase Dashboard > SQL Editor apres avoir lie Firebase dans
-- Authentication > Third-Party Auth > Firebase (projet examoutilmarie).
--
-- Ce que le code de l'application attend de ce script :
--
--   1. Un bucket nomme exactement "profile-photos" (voir PROFILE_PHOTOS_BUCKET dans
--      src/supabase/config.ts), PRIVE : aucune URL publique ne doit fonctionner, puisque
--      l'affichage passe par une URL signee (createSignedUrl).
--   2. Une limite de 2 Mo par fichier et les images seulement, pour rester coherent avec
--      la validation de src/services/profile-photo.ts (MAX_BYTES, ALLOWED_TYPES).
--   3. Des politiques qui isolent les utilisateurs les uns des autres : chacun ne peut lire,
--      ajouter, remplacer et effacer que les fichiers de SON dossier. Le chemin utilise par
--      l'application est "<uid>/avatar" (voir cheminPhoto dans profile-photo.ts), donc le
--      premier segment du chemin est l'UID de l'utilisateur.
--   4. L'UID en question est celui du jeton Firebase verifie par Third-Party Auth : les
--      politiques doivent le lire dans le jeton, et refuser un jeton qui ne vient pas de
--      VOTRE projet Firebase.
--
-- Verification : une fois connecte dans l'application, le televersement d'une photo doit
-- reussir, et la photo doit s'afficher. Un echec "new row violates row-level security
-- policy" signifie que les politiques ne reconnaissent pas l'utilisateur.


-- Supabase doit recevoir un jeton Firebase avec le custom claim role=authenticated.
-- Firebase n'ajoute pas ce claim par defaut : le faire attribuer aux comptes (anciens et
-- nouveaux) par une fonction Firebase Admin / Authentication blocking function.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'profile-photos',
  'profile-photos',
  false,
  2097152,
  array['image/png', 'image/jpeg', 'image/webp', 'image/gif']
)
on conflict (id) do update set
  name = excluded.name,
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "profile photos read own" on storage.objects;
drop policy if exists "profile photos insert own" on storage.objects;
drop policy if exists "profile photos update own" on storage.objects;
drop policy if exists "profile photos delete own" on storage.objects;

create policy "profile photos read own"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
    and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/examoutilmarie'
  );

create policy "profile photos insert own"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
    and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/examoutilmarie'
  );

create policy "profile photos update own"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
    and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/examoutilmarie'
  )
  with check (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
    and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/examoutilmarie'
  );

create policy "profile photos delete own"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'profile-photos'
    and (storage.foldername(name))[1] = (select auth.jwt() ->> 'sub')
    and (select auth.jwt() ->> 'iss') = 'https://securetoken.google.com/examoutilmarie'
  );
