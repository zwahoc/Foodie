<div align="center">
  <h1>Foodie</h1>
  <p><strong>Find somewhere new to eat, see what friends ordered and save places for later.</strong></p>
  <p>
    <img src="https://img.shields.io/badge/Flutter-3.41.8-027DFD" alt="Flutter 3.41.8">
    <img src="https://img.shields.io/badge/Dart-3.11.5-01579B" alt="Dart 3.11.5">
    <img src="https://img.shields.io/badge/backend-Supabase-21875E" alt="Backend: Supabase">
    <img src="https://img.shields.io/badge/platform-iOS%20%7C%20Android-E64A35" alt="Platforms: iOS and Android">
    <a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-2EA44F" alt="MIT licence"></a>
  </p>
  <img src="docs/images/social-preview.png" width="760" alt="Foodie's Discover feed beside a Blind Box card for a ramen restaurant">
  <p><small>iPhone simulator screens with fictional accounts, sample photos and a fixed location.</small></p>
</div>

At university in Setapak, the three of us would scroll through restaurant reviews at
lunchtime and still end up at the same place. **Blind Box** gives us a shortlist
with an element of surprise.

We built Foodie for a mobile development assignment. [@zwahoc](CONTRIBUTORS.md) worked
on Blind Box, feed ranking, search and restaurant management. This is a snapshot of
the completed team project. It is no longer maintained.

## Pick a place for lunch

Shake the phone or choose **Tap to Discover**. Tap the edges of a card to browse photos
or the centre to see directions and related posts. Swipe right to save a restaurant or
left to skip it. Swipe history lets you find a place you passed over.

<table>
  <tr>
    <td align="center" width="50%"><img src="docs/images/ios-restaurant.webp" width="260" alt="Miso Alley with its distance, price range and directions"></td>
    <td align="center" width="50%"><img src="docs/images/ios-collections.webp" width="260" alt="Collections with Saved Restaurants, Saved Posts and a Weekend bites list"></td>
  </tr>
  <tr>
    <td align="center">Check the distance and price before you go.</td>
    <td align="center">Keep a shortlist or share it with friends.</td>
  </tr>
</table>

Want to see what other diners liked? Follow friends, search posts by hashtag or browse
Discover. A post can also suggest a missing restaurant. An admin reviews the suggestion
before the post appears in the feed.

## Why the deck changes

Suppose you often save Japanese restaurants. A ramen shop 10 km away earns 30 points
for distance and 20 for matching your taste. A shop less than 5 km away gets 50 points
for distance alone. Foodie shuffles **within each group** before dealing
the cards. The closest restaurant can lose the first spot, but a favourite cuisine still
has a better chance of appearing early.

The [Flutter screen](lib/features/restaurant/screens/blind_box_screen.dart) sends a
right swipe to the [Blind Box repository](lib/data/repositories/blind_box_repository.dart).
It records the swipe and saves the restaurant to the default collection in Supabase.
The next deck uses the cuisines of saved restaurants as preference signals.
[See the scoring rules and data flow](docs/architecture.md).

## Try it

Use Flutter, an iOS simulator or Android device, and a fresh Supabase development project.
The [setup guide](docs/setup.md) covers toolchains, eight-digit email codes and sign-in.

1. Follow the [database guide](supabase/README.md) and load the 519 restaurant listings.
2. From the repository root, run `cp .env.example .env` and `flutter pub get`.
3. Set `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `.env` to your project URL and
   **publishable** key. Flutter bundles this file.
4. Run `flutter run`, register a test account and save a place in Blind Box.
   Look for it under **Collections → Saved Restaurants**.

The seed contains no accounts or posts. [Import the restaurant photos](supabase/README.md#optional-restaurant-photos)
to see them on the cards. Create a post to populate the feed.

## What we checked

| Check | Result |
| --- | --- |
| Flutter 3.41.8 and Dart 3.11.5 | Android debug APK and iOS simulator builds passed. The simulator opened the login screen. |
| Automated tests | Both tests passed. The login screen rendered and all 500 restaurant IDs fit into batched requests under 8 KiB each. |
| Disposable local Supabase | Email verification, search, swipes, saves, posting, comments and approval permissions passed with the included catalogue. |

Physical devices, social sign-in and signed store builds remain unverified. The app
uses public image URLs and stores account sessions locally. Use test data only.

## Project guides

- [Architecture and ranking](docs/architecture.md) · Blind Box, Discover and search
- [Database model](docs/database.md) · relationships, approvals and access rules
- [Setup and troubleshooting](docs/setup.md) · build commands and known limitations
- [Security](SECURITY.md) · session storage, privacy and reporting

## Team and reuse

See [the three contributors](CONTRIBUTORS.md) for the original team's work.
Foodie’s code is licensed under the [MIT License](LICENSE). Restaurant data, photographs
and dependencies are covered separately in the [third-party notices](THIRD_PARTY_NOTICES.md).
