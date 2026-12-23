# Database model

The [installation scripts](../supabase/README.md) reconstruct the database expected by the
mobile client. Mixed-case column names and named foreign keys matter because the app
identifies joins by name. The diagrams omit individual fields. See the
[schema](../supabase/schema.sql) for keys and constraints.

## Discovery and collections

```mermaid
erDiagram
    Cuisine |o--o{ Restaurant : primary
    Cuisine ||--o{ Restaurant_Cuisine : tags
    Restaurant ||--o{ Restaurant_Cuisine : has
    Restaurant ||--o{ Restaurant_Image : displays
    Restaurant ||--o{ swipe_history : appears_in
    User ||--o{ swipe_history : records
    User ||--o{ collections : owns
    collections ||--o{ collections_item : contains
    Restaurant |o--o{ collections_item : saved_place
    Post |o--o{ collections_item : saved_post
    collections ||--o{ collections_shares : grants
    User ||--o{ collections_shares : receives
```

Each saved item links to one restaurant or one post. The owner controls the collection.
Other signed-in users can read public collections or ones explicitly shared with them.
The original sharing flow also sets the collection's public flag. Swipes remain private.

## Accounts, posts and review

```mermaid
erDiagram
    AuthUser ||--o| User : identifies
    User ||--o{ UserImage : displays
    User ||--o{ Follower : follows
    User ||--o{ Follower : followed_by
    User ||--o{ Notification : receives
    User ||--o| Notification_Settings : configures
    User ||--o{ Post : publishes
    Restaurant |o--o{ Post : tagged
    RestaurantApproval |o--o{ Post : pending
    Post ||--o{ Post_Image : contains
    Post ||--o{ post_hashtag : tagged
    hashtag ||--o{ post_hashtag : labels
    Post ||--o{ Likes : receives
    User ||--o{ Likes : gives
    Post ||--o{ Comment : receives
    Comment ||--o{ Reply : receives
    Post |o--o{ Report : reported
    Comment |o--o{ Report : reported
```

- Supabase Auth owns credentials. The legacy profile field named `password` accepts only
  the client's fixed markers or an empty string. Never store an actual password there.
- The [policies](../supabase/policies.sql) and [functions](../supabase/functions.sql)
  are a reconstruction for development. Registration can check usernames. The email
  check only matches a signed-in user's own address. Supabase Auth handles registration.
- Authors can edit and archive posts. Moderators control blocking and restaurant approval.
  Likes adjust the post counter through a trigger. A report targets one post or comment.
  The database rejects self-reports and duplicate reports about the same target.
- `Reply` and `Notification_Settings` are retained for compatibility with the original
  model and have no active client permissions.

## Image storage

The [bucket policies](../supabase/storage.sql) control writes. All four buckets serve
public URLs, including images associated with private collections or unapproved posts.

| Bucket | Purpose | Writer |
| --- | --- | --- |
| `user_images` | Avatar under the user's ID | Account owner |
| `post_images` | Post gallery | Signed-in users |
| `restaurant_approval_image` | Suggested restaurant photos | Signed-in users |
| `restaurant_images` | Restaurant gallery and seed images | Admin or project operator |

The database stores image URLs. Importing rows does not copy image bytes.
