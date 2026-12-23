# How Foodie works

The Flutter app calls Supabase directly. The [entry point](../lib/main.dart) loads
configuration, listens for session changes and handles incoming profile links.
The five tabs cover Home, Collections, Add Post, Blind Box and Profile. Admin accounts
have a separate dashboard.

```mermaid
flowchart LR
    Screens["Cupertino screens"] --> Repos["Dart repositories"]
    Repos --> Auth["Supabase Auth"]
    Repos --> API["Data API"]
    API --> DB["PostgreSQL with row level security"]
    Repos --> Storage["Image storage"]
    Screens --> Device["Location and motion sensors"]
    Screens --> Prefs["Local preferences"]
```

[Features](../lib/features/) contain screens and interaction state. Most data access
goes through [repositories](../lib/data/repositories/), with a few direct queries in
the screens. [Models](../lib/data/models/) turn nested query results into Dart objects.
The original package name, `taste_spot`, also appears in the mobile project settings.

## What goes into a Blind Box card?

[Blind Box](../lib/data/repositories/blind_box_repository.dart) starts with enabled
restaurants with coordinates. It fetches extra cuisine tags in batches of 100 to keep the
request URLs short. It derives preferences from saved restaurants and their cuisine tags.

| Condition | Points |
| --- | ---: |
| Within 5, 15 or 50 km, using the closest matching band | 50, 30 or 10 |
| Preferred main cuisine | 20 |
| Each matching extra cuisine | 5 |
| Selected cuisine matches the main or an extra cuisine | 15 or 5 |
| Added within 7 or 30 days | 10 or 5 |

A restaurant 10 km away with a preferred main cuisine scores 50 points. That puts it in
the first group. The second starts at 20 and the third contains the rest. Foodie shuffles
each group separately. Without location access, distance adds no points. A previously
swiped place can appear again. Swipe history records the choice separately from saving.

## Discover and search

The [Discover feed](../lib/data/repositories/feed_repository.dart) scores a pool of
candidates before pagination. It combines saved preferences, proximity, freshness and
engagement, then subtracts a penalty for past interactions. A save counts three times
as much as a like in the engagement term. A second pass defers posts after two from the
same restaurant or four from the same cuisine. Deferred posts remain eligible.

[Search](../lib/data/repositories/search_repository.dart) scores restaurants and posts
separately. It weighs names, addresses and approximate text matches for restaurants.
For posts, exact hashtags and title phrases rank ahead of weaker caption or location
matches. Results support Top, Latest and Nearby ordering.

## From suggestion to post

A new restaurant suggestion creates a [pending approval](../lib/data/repositories/restaurant_approval_repository.dart).
The associated post stays pending until an admin makes a decision. Approval links the post
to a restaurant and clears its pending state. Rejection blocks the post. These updates
span multiple client requests. A network interruption can leave a partial result.

See the [database model](database.md) for the relationships and access rules.

## Saved posts

The initial post query can return an unset bookmark even for a saved post. After the detail
screen opens, it checks the signed-in user's collections and updates the icon. This can
briefly display an unsaved state. The saved item remains in the collection.
