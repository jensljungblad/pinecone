# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

Account.first_or_create!

family = Circle.find_or_create_by!(name: "Family")
friends = Circle.find_or_create_by!(name: "Friends")

User.find_or_create_by!(username: "jensljungblad") do |u|
  u.name = "Jens Ljungblad"
  u.password = "password"
  u.admin = true
end

User.find_or_create_by!(username: "chandracarney") do |u|
  u.name = "Chandra Carney"
  u.password = "password"
end

User.find_or_create_by!(username: "linnealjungblad") do |u|
  u.name = "Linnea Ljungblad"
  u.password = "password"
end

User.find_or_create_by!(username: "robinrundkvist") do |u|
  u.name = "Robin Rundkvist"
  u.password = "password"
end

User.find_or_create_by!(username: "rickardolsson") do |u|
  u.name = "Rickard Olsson"
  u.password = "password"
end

%w[ jensljungblad chandracarney linnealjungblad ].each do |username|
  Membership.find_or_create_by!(circle: family, user: User.find_by!(username: username))
end

%w[ robinrundkvist rickardolsson ].each do |username|
  Membership.find_or_create_by!(circle: friends, user: User.find_by!(username: username))
end
