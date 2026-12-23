# Supabase setup

Use a fresh development project. These scripts reconstruct Foodie's application tables
and policies on top of Supabase Auth and Storage. They contain no accounts or sessions.

## Install in order

Run each file in the SQL editor as the project owner. Keep `foodie_private` outside the
schemas exposed by the Data API. Enable the Data API for `public`.

| Step | Script | Result |
| --- | --- | --- |
| 1 | [schema.sql](schema.sql) | 22 application tables with row level security enabled |
| 2 | [functions.sql](functions.sql) | Access helpers, sign-up compatibility and triggers |
| 3 | [policies.sql](policies.sql) | Client grants, visibility and ownership rules |
| 4 | [storage.sql](storage.sql) | Four public image buckets with restricted writes |
| 5 | [seed.sql](seed.sql) | 519 restaurants, 55 cuisines and 30 extra cuisine links |

The first four scripts assume an empty installation. Stop at the first error. The seed
skips existing IDs on repeat runs. It contains no accounts, sessions or social activity.

Continue with [email confirmation and app setup](../docs/setup.md#configure-a-development-project).
Open Blind Box with **Tap to Discover**. Cards without photos show a placeholder.

## Optional restaurant photos

The [manifest](restaurant-images.csv) links 513 WebP files in
[images/restaurants](images/restaurants/) to 510 restaurants. The app reads images
from Supabase Storage. Importing the SQL alone does not transfer image files.

1. From the repository root, replace the placeholder with the hosted project's
   20-character reference. This command validates the local files and generates
   `supabase/restaurant-images.local.sql` without making network requests.

   ```sh
   python3 supabase/prepare_images.py YOUR_PROJECT_REF
   ```

2. Review the generated URLs and the [material notices](../THIRD_PARTY_NOTICES.md).
   The destination bucket serves public images. Only upload photos you can share.
3. To upload, repeat the command with `--upload`. Confirm the destination before
   entering the project secret key at the hidden prompt. Keep it out of Flutter,
   command arguments and Git.
4. After a successful upload, run the generated SQL in the same project's SQL editor.
   The helper writes to `restaurant_images/seed/` without replacing existing objects.

## Verify

```sql
select count(*) as restaurants from public."Restaurant";
select count(*) as images, count(distinct restaurant_id) as places_with_photos
from public."Restaurant_Image";
```

Expect 519 restaurants on a fresh seed. After importing photos, the second query
should return 513 images across 510 restaurants.
