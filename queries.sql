-- EventHive Event Booking System · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1
-- Booking history (all bookings, including cancelled)
select
  b.id as booking_id,
  u.name as attendee_name,
  e.id as event_id,
  e.title as event_title,
  b.tickets_booked as tickets_booked,
  b.total_price as total_price,
  b.status as status
from
  bookings as b
  inner join users as u on b.attendee_id = u.id
  inner join events as e on b.event_id = e.id
order by
  b.id asc;


-- Query 2
-- Events with no booking history (cancelled bookings still count as history)
select
  e.id as event_id,
  e.title as title,
  e.category as category
from
  events as e
where
  not exists (
    select
      1
    from
      bookings as b
    where
      b.event_id = e.id
  )
order by
  e.id asc;


-- Query 3
-- Available tech events starting on or after 1 Feb 2027 09:00 (Dhaka time)
select
  e.id as event_id,
  e.title as title,
  e.available_seats as available_seats,
  e.price as price
from
  events as e
where
  e.category = 'tech'
  and e.available_seats >= 1
  and e.date >= '2027-02-01 09:00:00+06'
order by
  e.date asc,
  e.id asc;


-- Query 4
-- Ticket sales and revenue (confirmed bookings only, events with more than 2)
select
  e.id as event_id,
  e.title as title,
  count(*) as confirmed_bookings,
  sum(b.tickets_booked) as tickets_sold,
  sum(b.total_price) as revenue
from
  events as e
  inner join bookings as b on b.event_id = e.id
where
  b.status = 'confirmed'
group by
  e.id,
  e.title
having
  count(*) > 2
order by
  revenue desc,
  e.id asc;
