password = "password123"

[
  { email: "member1@example.com", name: "Yubi Key", dob: "2002-04-15",
    gender: "Non-binary", phone: "613-555-0101", height: 172, weight: 70 },
  { email: "member2@example.com", name: "Franz Ferdinand", dob: "1998-09-23",
    gender: "Female", phone: "613-555-0102", height: 165, weight: 62 },
  { email: "member3@example.com", name: "Michael Kors", dob: "2000-01-08",
    gender: "Male", phone: "613-555-0103", height: 180, weight: 80 }
].each do |attributes|
  Member.find_or_create_by!(email: attributes.fetch(:email)) do |member|
    member.assign_attributes(attributes)
    member.password = password
  end
end

[ "admin1@example.com", "admin2@example.com" ].each do |email|
  Admin.find_or_create_by!(email: email) do |admin|
    admin.password = password
  end
end

[
  { email: "trainer1@example.com", name: "Bobby Pennington" },
  { email: "trainer2@example.com", name: "Alexa Sharp" },
  { email: "trainer3@example.com", name: "Ebaad Ahmed" }
].each do |attributes|
  Trainer.find_or_create_by!(email: attributes.fetch(:email)) do |trainer|
    trainer.assign_attributes(attributes)
    trainer.password = password
  end
end
