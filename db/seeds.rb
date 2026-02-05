# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create users
User.find_or_create_by!(email_address: "admin@example.com") do |user|
  user.password = "password"
  user.password_confirmation = "password"
  user.user_type = :admin
end

User.find_or_create_by!(email_address: "librarian@example.com") do |user|
  user.password = "password"
  user.password_confirmation = "password"
  user.user_type = :librarian
end

User.find_or_create_by!(email_address: "member@example.com") do |user|
  user.password = "password"
  user.password_confirmation = "password"
  user.user_type = :member
end

puts "Users seeded!"

# Create books
Book.find_or_create_by!(isbn: "978-0321765723") do |book|
  book.title = "The Lord of the Rings"
  book.author = "J.R.R. Tolkien"
  book.genre = "Fantasy"
  book.total_copies = 5
end

Book.find_or_create_by!(isbn: "978-0743273565") do |book|
  book.title = "The Hitchhiker's Guide to the Galaxy"
  book.author = "Douglas Adams"
  book.genre = "Science Fiction"
  book.total_copies = 3
end

Book.find_or_create_by!(isbn: "978-0451524935") do |book|
  book.title = "1984"
  book.author = "George Orwell"
  book.genre = "Dystopian"
  book.total_copies = 2
end

puts "Books seeded!"
