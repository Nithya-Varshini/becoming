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

Windows Smart App Control blocks Flutter's release compiler on this PC, so GitHub builds the file and this PC signs it. The key and its password never leave this PC.

1. For every upload after the first, raise the number after `+` in `pubspec.yaml`.
2. Push a tag: `git tag v1.0.0`, then `git push origin v1.0.0`.
3. When the build is done: `gh run download --name app-unsigned --dir build/play`
4. Sign it: `dart tool/sign.dart build/play/app-unsigned.aab`
5. Upload `build/play/app-release.aab` to Play Console.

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
| Data safety: collect or share data? | No. Everything is handled only on the phone |
| Advertising ID | No |
| Government app | No |
| Financial features | None |
| Health | No health features |
| News | No |

Content rating: category "All other app types". Answer No to violence, sexual content, language, drugs, gambling, users communicating, sharing location and buying digital goods. Clips are seen only by the person who films them.

These answers fit version 1.0.0. If you add ads, analytics or a server, change them and the privacy policy first.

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
