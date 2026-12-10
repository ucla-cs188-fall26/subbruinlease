<p align="center">
  <img src="./logo.png" alt="subBruinLease Logo" width="350">
</p>

<h1 align="center">subBruinLease</h1>

<p align="center">
  Short-term housing, Bruin to Bruin.
</p>

A place for UCLA students to post and find subleases for
summer, study abroad, internships, and other times they're away.

## Quick Start — CS 188 Final Project

The application can be run locally using mock data without configuring external services or
database credentials.

**Prerequisite:** Node.js 20.9 or newer and npm.

1. Clone the repository:

   ```bash
   git clone https://github.com/ucla-cs188-fall26/subbruinlease.git
   cd subbruinlease
   ```

2. Install dependencies:

   ```bash
   npm install
   ```

3. Start the development server:

   ```bash
   npm run dev
   ```

4. Open http://localhost:3000 in your browser.

5. Navigate to the login page and select **Demo Bruin** to access the application as a student.

### Core Features to Test

**Finding a sublease:** Browse listings, apply search filters, view listing details, save a
listing, and send a message to the poster.

**Posting a sublease:** Create a listing, upload photos, publish the listing, and manage its
availability through My Listings.

### Demo Mode

The application uses mock data by default. Changes are stored in memory and reset when the
development server restarts. No Supabase or Resend credentials are required for the local
demonstration.

## Stack

- [Next.js](https://nextjs.org) 16 (App Router, Cache Components) + React 19 + TypeScript
- [Tailwind CSS](https://tailwindcss.com) v4 — theme tokens live in `src/app/globals.css`
- [lucide-react](https://lucide.dev) icons
- Supabase (auth, database, storage). Until the database is ready, the app runs on fake data
  from local files.

## Getting started

```bash
npm install
cp .env.example .env.local   # optional; defaults to fake data
npm run dev
```

Open http://localhost:3000.

| Script              | What it does              |
| ------------------- | ------------------------- |
| `npm run dev`       | Start the dev server      |
| `npm run build`     | Production build          |
| `npm run lint`      | ESLint                    |
| `npm run typecheck` | TypeScript, no emit       |
| `npm test`          | Unit tests (Vitest)       |

## Running the demo with Supabase

The steps above run on fake data with no setup. To run the full app against a real Supabase
project (real sign-in by email code, photo uploads, data that persists), do this once.

**You need:** Node.js 20.9 or newer, a [Supabase](https://supabase.com) project, and a
[Resend](https://resend.com) account (for sign-in and message emails).

1. **Install.**

   ```bash
   git clone <this repo> && cd subbruinlease
   npm install
   ```

2. **Fill in `.env.local`.** Copy `.env.example` to `.env.local` and set:

   | Variable | Where to find it |
   | --- | --- |
   | `DATA_SOURCE` | `supabase` |
   | `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Supabase → Project Settings → API |
   | `SUPABASE_SERVICE_ROLE_KEY` | same page, `service_role` key. Server-only: never share or commit it |
   | `RESEND_API_KEY` | Resend → API Keys → Create (Sending access) |

3. **Create the database.** This applies everything in `supabase/migrations/` (tables, access
   rules, the UCLA-only signup check, the photo bucket):

   ```bash
   npx supabase login
   npx supabase link --project-ref <your project ref>   # the id in your project's URL
   npx supabase db push
   ```

4. **Set up sign-in in the Supabase dashboard** (Authentication section):

   - **Hooks → Before User Created:** turn on, type *Postgres*, function
     `public.hook_restrict_signup_to_ucla`. Only `@ucla.edu` and `@g.ucla.edu` can sign up.
   - **Sign In / Providers → Email:** Email OTP length `6`.
   - **Emails → Templates:** paste `supabase/templates/magic_link.html` into **Magic Link** and
     `supabase/templates/confirmation.html` into **Confirm signup** (both must contain
     `{{ .Token }}`, the 6-digit code).
   - **Emails → SMTP Settings:** turn on custom SMTP. Host `smtp.resend.com`, port `465`,
     username `resend`, password = a Resend API key (the same one as `RESEND_API_KEY` is fine),
     sender `onboarding@resend.dev`.
   - **URL Configuration:** Site URL `http://localhost:3000`.

   With the `onboarding@resend.dev` sender, Resend only delivers to the email address your
   Resend account uses, so only that person can get sign-in codes. Verify your own domain in
   Resend (and use it as the sender) to let anyone sign in.

5. **Load the demo listings** (6 fictional posters, 8 live listings with photos, one open
   report). Safe to run again; `supabase/demo-data-remove.sql` takes it out.

   ```bash
   npx supabase db query --remote -f supabase/demo-data.sql
   ```

6. **Start the app and sign in.**

   ```bash
   npm run dev          # or, for faster pages: npm run build && npm start
   ```

   Open http://localhost:3000/login, enter your UCLA email, and type in the 6-digit code from
   the email. Sign in before a demo so you aren't waiting on email live; the session lasts.

7. **Make yourself an admin** (after your first sign-in):

   ```bash
   npx supabase db query --remote "update public.profiles set role = 'admin' where email = 'you@g.ucla.edu'"
   ```

### Demo walkthrough

| Step | Where | What to show |
| --- | --- | --- |
| Browse | `/` | Search "Landfair", filter by dates, rent, room type; sort by price. Works signed out too |
| Listing | click a card | Photos, details, approximate location only, poster's public profile |
| Save | heart on a card or listing | It appears on `/saved` |
| Post | `/listings/new` | Fill in the form, add photos, publish. Up to 5 open listings |
| Manage | `/dashboard` | Edit, mark unavailable, reopen, close |
| Message | "Message the poster" on a listing | Shows under Sent in `/inbox` (demo posters can't receive email) |
| Report | "Report this listing" on a listing | Goes to the admin queue |
| Moderate | `/admin` | Hide or restore a listing, dismiss reports, suspend a user |

If sign-in says *"We couldn't send a code right now"*, the terminal running the app prints
Supabase's reason. "Error sending … email" means the SMTP password in step 4 is wrong.

## Project structure

```
src/
  app/                 routes (pages, layouts)
  components/
    layout/            header, footer, logo
    ui/                Button, Card, Badge, form fields, Container
    listings/          listing display components
  lib/
    types.ts           data model (source of truth)
    data/              data-access layer: getDataStore()
      store.ts         the DataStore interface
      mock/            fake in-memory data (seed.ts) + implementation
    search.ts          Explore filters: date matching, URL params, sorting
    format.ts          money/date formatting
    labels.ts          human-readable labels for enums
docs/data-model.md     tables + access rules for the database
public/brand/          logo
```

## Data

Pages never talk to a database directly. They call `getDataStore()` from `@/lib/data`, which
returns an implementation of the `DataStore` interface:

- `DATA_SOURCE=mock` (default): fake data from `src/lib/data/mock/seed.ts`. Edits live in
  memory and reset when the dev server restarts.
- `DATA_SOURCE=supabase`: the real database, through `src/lib/data/supabase/supabase-store.ts`
  (server-side, with the service role key; permission checks happen in the server code). Photos
  go to the `listing-images` storage bucket and sign-in uses Supabase Auth. See
  [docs/data-model.md](docs/data-model.md) for the tables and access rules.

Fake accounts (mock mode): `demo@ucla.edu` (regular student with a few listings) and `admin@ucla.edu`.

### Supabase setup

- `supabase/migrations/`: tables, Row Level Security, the UCLA-only signup hook, and storage buckets
- `src/lib/database.types.ts`: TypeScript types generated from that schema
  (`npx supabase gen types typescript --remote > src/lib/database.types.ts`)
- `src/lib/supabase/`: browser, server, and service-role clients, plus `updateSession`
  (session refresh, called from `src/proxy.ts`)
- `src/app/auth/confirm/`: the magic-link confirmation route, with `src/lib/auth/safe-next.ts`
  guarding its redirects (`npm run test:redirect`)

**Demo data.** A new database is empty. `supabase/demo-data.sql` adds the same posters and
listings as mock mode (with Unsplash photos and one open report). It's safe to run twice, and
`supabase/demo-data-remove.sql` takes it all out again:

```bash
npx supabase db query --remote -f supabase/demo-data.sql
npx supabase db query --remote -f supabase/demo-data-remove.sql
```

Demo posters have `@demo.subbruinlease.invalid` emails, so nobody can sign in as them and
messages to their listings are saved but never emailed to anyone.

## Search & filters

The Explore page (`/`) keeps every filter in the URL, for example
`/?from=2027-06-15&to=2027-08-15&room=private&maxRent=1500`, so searches can be shared and the
Back button works. The rules live in `src/lib/search.ts` and are covered by
`src/lib/search.test.ts`:

- **Dates:** a listing matches only if your whole stay fits inside its availability window.
  Listings marked "flexible dates" get 7 days of slack on each end.
- **Text:** every word must appear in the title, description, neighborhood or location.
- Rent is a maximum and includes the limit. Room type, neighborhood and "furnished only" are
  exact matches.

## Listing pages

`/listings/[id]` shows photos, details, price, the poster, and similar places. Who can open
a listing is decided in `src/lib/listings.ts`:

| Status                    | Who can open it        |
| ------------------------- | ---------------------- |
| published, unavailable    | anyone with the link   |
| draft, closed, hidden     | the owner and admins   |

Everyone else gets a "This listing isn't available" page, and link previews never show a
private listing's title.

## Posting a listing

`/listings/new` is a five-part form (basics, dates and price, the space, photos, sublease
permission). Students can **save a draft** or **publish**. Validation rules live in
`src/lib/listing-schema.ts` and run on the server, so they can't be skipped.

Photos upload one at a time to `POST /api/uploads` as soon as they're picked. The browser
shrinks big phone photos first, then the server checks that the file really is an image and
re-encodes it, which strips location data. With fake data, photos are saved in `.data/uploads/`
(ignored by git) and disappear from listings when the server restarts, like the rest of the
fake data. With `DATA_SOURCE=supabase` they go to the public `listing-images` storage bucket.

## Managing listings

`/dashboard` (My Listings) shows a student's listings with status tabs. From there, or from
the listing page itself, owners can:

| From        | Actions                                   |
| ----------- | ----------------------------------------- |
| Draft       | Publish, Discard                          |
| Live        | Mark unavailable, Close                   |
| Unavailable | Mark available, Close                     |
| Closed      | none (post a new listing instead)         |
| Hidden      | none (set by moderators)                  |

These rules live in `src/lib/listings.ts`. Publishing needs at least one photo and a
move-out date in the future. `/listings/[id]/edit` reuses the posting form. Edits to a live
listing go up right away and have to stay complete; drafts can stay unfinished.

## Saved listings

Every listing card and listing page has a bookmark button. Signed-out visitors who tap it
are sent to sign in, then back to the same page. `/saved` lists everything a student saved,
newest first:

- **Available**: live listings, shown as cards
- **Not available right now**: the poster paused it. It may come back, so it stays
- **No longer available**: closed by the poster, or removed by moderators (no details shown)

Saved listings never disappear on their own; students remove them. Only live listings can
be newly saved, never your own, and up to 100 at a time. These rules live in
`src/lib/favorites.ts` and match the database's `favorites` policies.

## Messaging posters

Signed-in students message a poster from the listing page. The sparkle button in the
message box fills in a friendly starter message (with a blank to fill in about yourself).

- The message is saved and **emailed to the poster** with Reply-To set to the sender, so
  the poster replies from their own email. The poster's address is never shown.
- `/inbox` shows messages received (mark as read, archive, reply by email) and sent.
- Limits: 20–1,000 characters, one message per listing per day, 5 per hour, 20 per day.
  Rules live in `src/lib/inquiries.ts`.

**Email setup:** without `RESEND_API_KEY`, emails are printed in the terminal running
`npm run dev`, so everything works locally with no setup. To send real email, add a
[Resend](https://resend.com) key and `EMAIL_FROM` (on a domain verified in Resend) to
`.env.local`. Sending code: `src/lib/email/`.

## Reports & moderation

Any signed-in student can **Report this listing** from a listing page (reason + optional
details). Reporters stay anonymous to the poster; one open report per listing per person,
10 per day. Rules live in `src/lib/reports.ts`.

Admins (dev sign-in: **Admin**) get `/admin` and a "Moderator tools" card on listing pages:

| Action          | What happens                                                              |
| --------------- | ------------------------------------------------------------------------- |
| Hide listing    | Status becomes `hidden` (gone for everyone but the poster); reports resolved |
| Dismiss reports | Reports closed, listing stays up                                          |
| Restore listing | Hidden listing goes live again                                            |
| Suspend user    | They can't sign in, existing sessions stop working, live listings hidden  |
| Lift suspension | They can sign in again; hidden listings stay hidden until restored        |

With `DATA_SOURCE=supabase`, nobody is an admin until you promote someone. They need to
have signed in once (so they have a profile), then run, with their email:

```bash
npx supabase db query --remote "update public.profiles set role = 'admin' where email = 'someone@ucla.edu'"
```

They'll see `/admin` on their next page load. Set `role = 'student'` to undo it.

## Pages & polish

`/safety`, `/terms`, and `/privacy` are plain text pages (`src/app/*/page.tsx`). Have the
terms and privacy text reviewed before launch. Set `NEXT_PUBLIC_SUPPORT_EMAIL` to show a
contact address on them. Crashes show `src/app/error.tsx` (header and footer stay);
`global-error.tsx` covers the rare case where the layout itself fails. Pages were checked
with axe for WCAG AA issues.

## Deploying (Vercel)

The app builds on Vercel as is (`npm run build`). Before a real launch, finish the Supabase
step: with fake data, changes reset whenever the server restarts and photo uploads are
saved to local disk, which doesn't persist on Vercel. Set these in the Vercel project:
`AUTH_SECRET`, `DATA_SOURCE`, the Supabase keys, `RESEND_API_KEY`, `EMAIL_FROM`, and
`APP_URL` (your site's address, used in email links).

## Sign-in

Students sign in with a UCLA email (`@ucla.edu` or `@g.ucla.edu`) and a 6-digit code. There are
no passwords.

- **Mock mode** (`DATA_SOURCE=mock`): codes aren't emailed. They're printed in the
  terminal running `npm run dev` and shown on the code screen. The login page also has
  one-click "Demo Bruin" and "Admin" buttons. Sessions are signed cookies
  (`src/lib/auth/session.ts`). Set `AUTH_SECRET` in production.
- **Supabase mode** (`DATA_SOURCE=supabase`): Supabase Auth emails the code
  (`signInWithOtp` / `verifyOtp` in `src/lib/auth/supabase-auth.ts`) and keeps the session in
  its own cookies. The Supabase project needs: Email OTP length 6, `{{ .Token }}` in the
  Magic Link **and** Confirm signup email templates, and the `hook_restrict_signup_to_ucla`
  Before User Created hook turned on.
- `src/proxy.ts` refreshes the Supabase session (Supabase mode) and sends signed-out visitors
  from private pages to `/login`. Every private page
  and server action also checks with `requireUser()` / `requireAdmin()` from
  `src/lib/auth/current-user.ts`.
- Anything that reads the signed-in user must be inside a `<Suspense>` boundary (a Next.js
  16 Cache Components rule).

## Theme

| Token          | Value     | Use                         |
| -------------- | --------- | --------------------------- |
| `bruin-600`    | `#3166AB` | Logo blue, primary actions  |
| `gold-400`     | `#F5BA3B` | Logo gold, highlights       |
| `cream`        | `#FCF9F2` | Page background             |
| `font-display` | Fredoka   | Headings, buttons           |
| `font-sans`    | Nunito    | Body text                   |
