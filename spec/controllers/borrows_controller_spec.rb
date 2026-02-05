require "rails_helper"

RSpec.describe "BorrowsController", type: :request do
  def app
    Rails.application
  end

  def authenticated_headers(user = nil)
    user ||= create(:user, :librarian)

    session = user.sessions.create!

    {
      "HTTP_AUTHORIZATION" => "Token token=#{session.token}"
    }
  end
  let(:users) { create_list(:user, 3) }
  let(:user) { users.first }
  let(:librarian) { create(:user, :librarian) }

  let(:book) { create(:book) }

  describe "GET /borrows" do
    it "returns a message when there are no borrows" do
      get "/borrows", {}, authenticated_headers(librarian)

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body)
      expect(body["message"]).to eq("There are no borrows fitting the search conditions.")
    end

    it "returns paginated borrows and metadata when there are results" do
      users.each do |user|
        create(:borrow, user: user, book: book, due_date: Date.today + 14.days)
      end

      get "/borrows", { per_page: 2, page: 1 }, authenticated_headers(librarian)

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body)

      expect(body["borrows"].size).to eq(2)
      expect(body["pagination"]["page"]).to eq(1)
      expect(body["pagination"]["per_page"]).to eq(2)
      expect(body["pagination"]["total_count"]).to eq(3)
      expect(body["pagination"]["total_pages"]).to eq(2)
    end
  end

  describe "POST /borrows" do
    it "creates a borrow with valid params" do
      params = {
        borrow: {
          user_id: user.id,
          book_id: book.id
        }
      }

      post "/borrows", params, authenticated_headers(librarian)

      expect(last_response.status).to eq(201)
      body = JSON.parse(last_response.body)
      expect(body["user_id"]).to eq(user.id)
      expect(body["book_id"]).to eq(book.id)
    end

    it "returns errors with invalid params" do
      post "/borrows", { borrow: { user_id: nil, book_id: nil } }, authenticated_headers(librarian)

      expect(last_response.status).to eq(422)
      body = JSON.parse(last_response.body)
      expect(body["message"]).to include("prevented the borrow creation")
    end
  end

  describe "GET /borrows/:id" do
    it "returns the borrow when found" do
      borrow = create(:borrow, user: user, book: book)

      get "/borrows/#{borrow.id}", {}, authenticated_headers(librarian)

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body)
      expect(body["id"]).to eq(borrow.id)
    end

    it "returns not found when borrow does not exist" do
      get "/borrows/999999", {}, authenticated_headers(librarian)

      expect(last_response.status).to eq(404)
      body = JSON.parse(last_response.body)
      expect(body["message"]).to eq("Borrow not found")
    end
  end

  describe "PUT /borrows/:id/return" do
    let(:borrow) { create(:borrow, user: user, book: book, due_date: Date.today + 1.day, return_date: nil) }

    it "successfully returns a borrow" do
      put "/borrows/#{borrow.id}/return", {}, authenticated_headers(librarian)

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body)
      expect(body["return_date"]).to eq(Date.today.to_s)
      expect(Borrow.find(borrow.id).return_date).to eq(Date.today)
    end

    it "returns not found when borrow does not exist" do
      put "/borrows/999999/return", {}, authenticated_headers(librarian)

      expect(last_response.status).to eq(404)
      body = JSON.parse(last_response.body)
      expect(body["message"]).to eq("Borrow not found")
    end
  end
end
