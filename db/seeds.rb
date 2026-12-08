# Seeding replaces the entire development or test database.
abort "Seeds can only reset development or test databases" unless Rails.env.development? || Rails.env.test?

ActiveRecord::Base.connection_handler.clear_all_connections!
reset = system({ "RAILS_ENV" => Rails.env }, Rails.root.join("bin/rails").to_s, "db:drop", "db:create", "db:schema:load")
abort "Could not reset the database" unless reset

password = "password123"

[
  { email: "member1@example.com", name: "Yubi Key", dob: "2002-04-15",
    gender: "Non-binary", phone: "613-555-0101", height: 172, weight: 70 },
  { email: "member2@example.com", name: "Franz Ferdinand", dob: "1998-09-23",
    gender: "Female", phone: "613-555-0102", height: 165, weight: 62 },
  { email: "member3@example.com", name: "Michael Kors", dob: "2000-01-08",
    gender: "Male", phone: "613-555-0103", height: 180, weight: 80 }
].each do |attributes|
  Member.create!(attributes.merge(password: password))
end

[ "admin1@example.com", "admin2@example.com" ].each do |email|
  Admin.create!(email: email, password: password)
end

[
  { email: "trainer1@example.com", name: "Bobby Pennington" },
  { email: "trainer2@example.com", name: "Alexa Sharp" },
  { email: "trainer3@example.com", name: "Ebaad Ahmed" }
].each do |attributes|
  Trainer.create!(attributes.merge(password: password))
end

admin = Admin.find_by!(email: "admin1@example.com")
trainer = Trainer.find_by!(email: "trainer1@example.com")
room = Room.create!(name: "Studio", capacity: 10)
starts_at = 1.day.from_now.beginning_of_day + 9.hours

trainer.availabilityWindows.build(starts_at: starts_at, ends_at: starts_at + 3.hours).save_with_trainer_lock!

[
  { name: "Yoga", genre: "group", capacity: 8 },
  { name: "Strength Training", genre: "group", capacity: 6 },
  { name: "Personal Training", genre: "personal", capacity: 1 }
].each_with_index do |attributes, index|
  session_start = starts_at + index.hours
  admin.sessions.build(attributes.merge(trainer: trainer, room: room,
    starts_at: session_start, ends_at: session_start + 1.hour)).save_with_room_and_trainer_lock!
end
