-- Bring a few database rules in line with the schema spec (and with what the app's server
-- code already enforces), so the same limits hold for anyone calling the API directly.
--
-- 1. Messages are 20–1,000 characters.
-- 2. Desired dates on a message are both given or both left out.
-- 3. Messages go only to published listings (not paused/unavailable ones).
-- 4. location_hint is 3–80 characters; house_rules at most 1,000.
-- 5. Students can't report their own listing.

-- 1 and 2: inquiries
alter table public.inquiries
  drop constraint inquiries_message_check,
  add constraint inquiries_message_check
    check (char_length(trim(message)) between 20 and 1000),
  drop constraint inquiries_dates_ordered,
  add constraint inquiries_dates_ordered
    check ((desired_from is null) = (desired_to is null)
           and (desired_to is null or desired_to > desired_from));

-- 4: listings
alter table public.listings
  drop constraint listings_location_hint_check,
  add constraint listings_location_hint_check
    check (char_length(trim(location_hint)) between 3 and 80),
  drop constraint listings_house_rules_check,
  add constraint listings_house_rules_check
    check (char_length(house_rules) <= 1000);

-- 3: only published listings take messages. (inquiries_not_to_self already stops
-- messaging your own listing.)
drop policy "active users message public listings" on public.inquiries;
create policy "active users message published listings"
  on public.inquiries for insert to authenticated
  with check (
    sender_id = (select auth.uid())
    and (select public.is_active_user())
    and exists (
      select 1 from public.listings l
      where l.id = listing_id and l.status = 'published'
    )
  );

-- 5: report listings you can see, but not your own.
drop policy "active users report visible listings" on public.reports;
create policy "active users report others' visible listings"
  on public.reports for insert to authenticated
  with check (
    reporter_id = (select auth.uid())
    and (select public.is_active_user())
    and status = 'open'
    and public.listing_is_visible(listing_id)
    and not public.is_listing_owner(listing_id)
  );
