# CREATIVE BY YNT — Premium Notes

Flutter Notes app for FlutLab, connected to a dedicated Supabase project.

- Repository: `mrblank199/creative-by-ynt-note`
- Supabase project: `creative-by-ynt-notes`
- Project ref: `afqovcbnfbcdybphvuqa`
- Supabase URL: `https://afqovcbnfbcdybphvuqa.supabase.co`
- Region: Tokyo (`ap-northeast-1`)

## Import into FlutLab

1. Open FlutLab and choose **Import from GitHub**.
2. Authorize FlutLab to access your private GitHub repository if prompted.
3. Select `mrblank199/creative-by-ynt-note` and branch `main`.
4. Wait for the Flutter project to import.
5. Run **Pub get**.
6. Press **Run** to launch the app.

## Supabase

The app uses Supabase email/password authentication and per-user cloud notes, with local SharedPreferences caching.

The dedicated Supabase project already has:
- `public.notes` table with Row Level Security enabled.
- A foreign key from `notes.user_id` to `auth.users.id`.
- Private `note-attachments` storage bucket and user-folder policies.

`supabase_setup.sql` is included as a reproducible setup reference. The migration has already been applied to the dedicated project; do not run it against any other Supabase project.

## Security and limitations

- The Flutter client uses the project's legacy anon/public client key. This key is designed for client use; never put a service-role or secret key in Flutter code.
- The app caches notes locally and synchronizes them when signed in and online.
- The current GitHub starter includes account login, notes CRUD, search, and cloud sync.
- Reminders/OS notifications, attachment upload, audio recording, and checklist UI are not implemented in this GitHub starter yet.
- The source has not yet been built in FlutLab. Run Pub get and Run there to verify the target environment.
- The existing `mrblank199's Project` Supabase project and the `hentaikabar` repository are not used or modified by this app.
