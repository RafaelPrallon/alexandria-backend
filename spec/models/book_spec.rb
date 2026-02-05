require "rails_helper"

RSpec.describe Book, type: :model do
  it "is valid with valid attributes" do
    book = Book.new(
      title: "Clean Code",
      author: "Robert C. Martin",
      genre: "Programming",
      isbn: "9780132350884",
      total_copies: 3
    )

    expect(book).to be_valid
  end

  it "is invalid without required attributes" do
    book = Book.new

    expect(book).not_to be_valid
    book.validate

    %i[title author genre isbn total_copies].each do |attr|
      expect(book.errors[attr]).to be_present
    end
  end

  it "requires total_copies to be a positive integer" do
    book = Book.new(
      title: "Clean Code",
      author: "Robert C. Martin",
      genre: "Programming",
      isbn: "9780132350884",
      total_copies: 0
    )

    expect(book).not_to be_valid
    book.validate
    expect(book.errors[:total_copies]).to be_present
  end

  it "enforces uniqueness of isbn" do
    Book.create!(
      title: "Clean Code",
      author: "Robert C. Martin",
      genre: "Programming",
      isbn: "9780132350884",
      total_copies: 3
    )

    duplicate = Book.new(
      title: "Another title",
      author: "Another author",
      genre: "Other",
      isbn: "9780132350884",
      total_copies: 2
    )

    expect(duplicate).not_to be_valid
    duplicate.validate
    expect(duplicate.errors[:isbn]).to be_present
  end
end
