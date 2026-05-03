# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

Setup.new(
  username: "jensljungblad",
  name: "Jens Ljungblad",
  password: "password"
).save!

family = Circle.find_by!(name: "Family")
friends = Circle.find_by!(name: "Friends")

User.create!(username: "chandracarney", name: "Chandra Carney", password: "password")
User.create!(username: "linnealjungblad", name: "Linnea Ljungblad", password: "password")
User.create!(username: "robinrundkvist", name: "Robin Rundkvist", password: "password")
User.create!(username: "rickardolsson", name: "Rickard Olsson", password: "password")

%w[ chandracarney linnealjungblad ].each do |username|
  Membership.create!(circle: family, user: User.find_by!(username: username))
end

%w[ robinrundkvist rickardolsson ].each do |username|
  Membership.create!(circle: friends, user: User.find_by!(username: username))
end
