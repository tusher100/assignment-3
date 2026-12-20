# EventHive Event Booking System

## Project Overview
EventHive is a PostgreSQL database project for an event booking platform.  
It stores users, events and bookings, and answers practical questions such as who booked which event, which events nobody has booked, which tech events still have seats, and how much revenue each event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations
- The database has three tables: users, events and bookings.
- One user can book the same event more than once, and one event can be booked by many users.
- Roles and booking statuses use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.
- A booking keeps its total price as it was on the day of booking. A later change to an event's price does not change old bookings.
- The number of available seats of an event always stays between zero and the total number of seats.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically.
- Cancelled bookings stay in the table as history, so they still count when we ask whether an event has ever been booked.

---

## Database Tables

### Users Table
Stores the people who use the platform.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the events that organizers create.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because two events can share a title)
- description (required)
- category (required)
- date (date and time with time zone)
- location (required)
- total_seats (greater than 0)
- available_seats (between 0 and total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

---

### Bookings Table
Stores every time a user books an event. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (1 or more)
- total_price (0 or more, fixed at booking time)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User → Events (organizer) | 1:N | N:1 | A user can organize zero or more events. Each event has one organizer. |
| User → Bookings (attendee) | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one attendee. |
| Event → Bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attendance) | M:N | M:N | A user can book many events and an event can be booked by many users. The bookings table sits in the middle and holds the extra data such as tickets, price and status. |

---

## ERD
<img width="2358" height="712" alt="erd drawio (2)" src="https://github.com/user-attachments/assets/28207eea-c3b4-4070-9ae2-389d39237a60" />

[EventHive ERD (interactive view)](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&edit=_blank&layers=1&nav=1&title=erd.drawio&dark=auto#Uhttps%3A%2F%2Fdrive.google.com%2Fuc%3Fid%3D1dSC-zWGSdat_I4okFyP98Qh3A321ZkWb%26export%3Ddownload)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN
Requirement:  
Show every booking with the attendee's name and the event's title, sorted by booking ID.

Explanation:  
The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.  
Every booking has a valid attendee and a valid event because of the foreign keys, so no booking is lost.  
Confirmed and cancelled bookings both appear, and ORDER BY booking ID gives the required order.

---

### Query 2: NOT EXISTS
Requirement:  
Find events that have never been booked.

Explanation:  
For each event, the inner SELECT looks for any row in bookings that points to it.  
NOT EXISTS keeps the event only when that search finds nothing.  
An event whose only booking was cancelled still has history, so it is not listed.

---

### Query 3: WHERE
Requirement:  
List tech events that still have seats and start on or after 2027-02-01 09:00:00+06.

Explanation:  
Three conditions are joined with AND: the category is tech, available_seats is at least 1, and the event date is on or after the cutoff (the exact cutoff time is included).  
A sold-out event is filtered out.  
The result is sorted by start time, then by event ID.

---

### Query 4: GROUP BY and HAVING
Requirement:  
For events with more than two confirmed bookings, show how many confirmed bookings, how many tickets and how much revenue each event has.

Explanation:  
WHERE removes cancelled bookings before the grouping happens, because WHERE filters rows.  
GROUP BY event ID makes one group per event, which keeps two events with the same title separate.  
HAVING then removes groups with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.  
The result is sorted by revenue (highest first), then by event ID.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Booking price stored at booking time
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against the sample dataset (5 users, 7 events, 15 bookings)

---

## Viva Video
[EventHive Viva Video](https://youtu.be/0AGTF5XToVM?si=jyhsFkmcJkSe8ICT)

---

## Conclusion
EventHive shows how a simple event booking platform can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
