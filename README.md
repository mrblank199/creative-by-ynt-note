# CREATIVE BY YNT — Premium Notes

Flutter Notes app starter for FlutLab. Uses a dedicated Supabase project:
- Project ref: `afqovcbnfbcdybphvuqa`
- Supabase URL: `https://afqovcbnfbcdybphvuqa.supabase.co`

The app uses Supabase email/password authentication, per-user cloud notes, and local SharedPreferences caching. The database has a `public.notes` table with Row Level Security enabled.

## Open in FlutLab
1. Open FlutLab and choose **Import from GitHub**.
2. Select `mrblank199/creative-by-ynt-note` (private repository access must be authorized).
3. Run **Pub get**.
4. Run the project.

## Notes
- Only the publishable/anon client key is included in the Flutter app. Never put a Supabase service-role key in client code.
- Reminders, OS notifications, audio recording, and attachment upload are not implemented in this starter commit yet.
- Build status has not been verified in FlutLab.
