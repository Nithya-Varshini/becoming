# From here to Google Play

Tick each step. All text is in `store/listing.md`.

## A. Safety first

- [ ] Copy the folder `C:\Users\Setup\becoming-keys` to a USB stick or a password manager. It holds your upload key and its password. Never share it or add it to git.
- [ ] Decide on the app ID `com.becoming.becoming`. It can never change after the first upload.

## B. Developer account

- [ ] Sign up at https://play.google.com/console and pay the one-time US$25.
- [ ] Verify your identity, and your phone with the Play Console app.
- [ ] Choose a support email. It is shown to everyone on your Play page, so a separate address is better than your personal one.

## C. Privacy page

- [ ] Get `docs/privacy.html` onto the `main` branch on GitHub.
- [ ] On GitHub: **Settings > Pages > Deploy from a branch > main > /docs > Save**.
- [ ] Open https://nithya-varshini.github.io/becoming/privacy.html in a private window. It must load.

## D. Build the file

Everything is built and signed on your own computer, with `android/key.properties`.

1. For every upload after the first, raise the number after `+` in `pubspec.yaml`.
2. Run `flutter build appbundle`.
3. Upload `build/app/outputs/bundle/release/app-release.aab` to Play Console.

If step 2 says "An Application Control policy has blocked this file", Windows Smart App Control is stopping Flutter's release compiler. Build on a computer without it, with a copy of `tool/google-services.json`, `android/key.properties` and the upload key.

## E. Create the app

- [ ] **Create app**: name from the listing, English, App, Free.
- [ ] Fill in the store listing and add the pictures.
- [ ] Choose the category and tags, and enter the support email.

### App content answers

| Question | Answer |
|---|---|
| Privacy policy | https://nithya-varshini.github.io/becoming/privacy.html |
| Ads | No |
| App access | Everything is available without special access |
| Target age | 13 and older. Don't tick the younger groups |
| Data safety: collect or share data? | Yes, collected. See the table below |
| Advertising ID | No |
| Government app | No |
| Financial features | None |
| Health | No health features |
| News | No |

Content rating: category "All other app types". Answer No to violence, sexual content, language, drugs, gambling, users communicating, sharing location and buying digital goods. Clips are seen only by the person who films them.

### Data safety, from version 1.0.0+2

Build 1.0.0+1 sends nothing. From 1.0.0+2 the app uses Firebase Crashlytics and Analytics. Put the new privacy policy online and save these answers before you send that build out.

- Is all data encrypted in transit? **Yes**
- Can people make an account? **No**
- Do you offer a way to ask for data to be deleted? **No**

| Data type | Collected | Shared | Required or optional | Why |
|---|---|---|---|---|
| Crash logs | Yes | No | Optional | Analytics |
| Diagnostics | Yes | No | Optional | Analytics |
| App interactions | Yes | No | Optional | Analytics |
| Approximate location | Yes | No | Optional | Analytics |
| Device or other IDs | Yes | No | Optional | Analytics |

None of it is processed only for a moment. "Optional" is right because of the switch under You. Location is only the country or region that Google works out from the internet address. Photos, videos, names and messages stay on the phone, so leave them out.

If you add ads or a server, change these answers and the privacy policy first.

## F. Test

- [ ] **Testing > Internal testing**: create a release, accept Play App Signing, upload the `.aab`, add your own email.
- [ ] Your phone has a development copy signed with another key, so the Play copy won't install over it. **Removing it deletes its days and clips.** Save clips you want to your album first, or use another phone.
- [ ] Try it: film, trim, filter, choose from the album, save to the album, a reminder arriving, a recap, a restart of the phone, dark and light mode, the privacy page.
- [ ] **Closed testing**: invite 15 to 20 people. At least 12 must stay opted in for 14 days in a row.
- [ ] Write down what they say and what you change. You are asked about it later.

Message for testers:

> Hi! I made an Android app called Becoming. You pick one small habit, film five seconds of it each day and earn belts. Google needs 12 people to test it for 14 days before I can publish. Could you join with this link, install it and use it on most days? Please don't leave the test before the 14 days are over. Tell me anything that is confusing or broken. Link: ...

## G. Publish

- [ ] **Dashboard > Apply for production**. Answer from your notes: how you found testers, how they used the app, what they said, what you changed. Use only what really happened.
- [ ] After approval: **Production**, choose countries, upload the release, send it for review.
- [ ] Follow "After launch" in `store/listing.md`.
