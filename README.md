# Jimbro

https://www.youtube.com/watch?v=qFcEPoLem3Y

[finalbosserd.pdf](https://github.com/user-attachments/files/36066582/finalbosserd.pdf)

This is my readme and report

I built this for the COMP 3005 Health and Fitness Club project using Ruby on Rails and PostgreSQL

Members can register and book personal training and join or leave group classes
Trainers can set availability and see their upcoming sessions
Admins can create and cancel group classes

## Running it

`psql` and `pg_dump` doit etre on votre PATH
With Homebrew:

```sh
export PATH="$(brew --prefix postgresql@15)/bin:$PATH"
bundle install
bin/rails db:prepare
bin/rails server
```

Open http://localhost:3000.

The first setup loads demo data and to reset it later run `bin/rails db:seed`.

Demo accounts all use `password123`:

- Member: `member1@example.com`
- Trainer: `trainer1@example.com`
- Admin: `admin1@example.com`

## Database

Active Record maps the Ruby models to database tables and handles most queries
Members and sessions connect through `session_attendances` so a member can join multiple sessions and a session can have multiple members

Rails checks trainer availability and room capacity and overlapping bookings
A PostgreSQL trigger rejects enrollments when a session is full even if u try and direct SQL insert
A unique index on member_id n session_id stops a member from joining the same session twice
The member_dashboard_summaries view counts each member's past group classes and upcoming booked sessions

The schema is in `db/structure.sql` insteda of `db/schema.rb` so the view and trigger are actually kept when you rebuild the database

## Scope

There is no profile editing, health history, goal tracking, billing, or equipment management since I didn't select these functions
