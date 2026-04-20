Post.delete_all
Client.delete_all

clients = 5.times.map do |i|
  Client.create!(name: "Client #{i + 1}", email: "client#{i + 1}@example.com")
end

17.times do |i|
  Post.create!(
    title: "Post ##{i + 1}",
    body: "Body of post #{i + 1}.",
    client: clients.sample
  )
end

puts "Seeded #{Client.count} clients and #{Post.count} posts."
