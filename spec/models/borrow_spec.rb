require "rails_helper"

RSpec.describe Borrow, type: :model do
  let(:user) { create(:user) }
  let(:user_overdue) { create(:user) }
  let(:user_future) { create(:user) }
  print("user emails: #{User.all.pluck(:email_address)}")

  let(:book) { create(:book) }

  it "belongs to a user and a book" do
    borrow = Borrow.new(user: user, book: book, due_date: Date.today + 7.days)
    expect(borrow).to be_valid
  end

  it "is invalid without a user" do
    borrow = Borrow.new(book: book, due_date: Date.today + 7.days)
    expect(borrow).not_to be_valid
    borrow.validate
    expect(borrow.errors[:user]).to be_present
  end

  it "is invalid without a book" do
    borrow = Borrow.new(user: user, due_date: Date.today + 7.days)
    expect(borrow).not_to be_valid
    borrow.validate
    expect(borrow.errors[:book]).to be_present
  end

  it "enforces uniqueness of book scoped to user" do
    Borrow.create!(user: user, book: book, due_date: Date.today + 7.days)

    duplicate = Borrow.new(user: user, book: book, due_date: Date.today + 14.days)

    expect(duplicate).not_to be_valid
    duplicate.validate
    expect(duplicate.errors[:book]).to be_present
  end

  it "defines a overdue scope that returns borrows overdue for a given date" do
    today = Date.today

    overdue    = create(:borrow, user: user_overdue, book: book, due_date: today - 1.day)
    on_time    = create(:borrow, user: user, book: book, due_date: today)
    in_future  = create(:borrow, user: user_future, book: book, due_date: today + 1.day)

    result = Borrow.overdue(today)

    expect(result).to include(overdue)
    expect(result).not_to include(on_time, in_future)
  end

  it "aliases borrowed_at to created_at" do
    borrow = create(:borrow, user: user, book: book, due_date: Date.today + 7.days)

    expect(borrow.borrowed_at).to eq(borrow.created_at)
  end
end
