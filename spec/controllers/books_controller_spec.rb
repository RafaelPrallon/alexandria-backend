require "rails_helper"

RSpec.describe "BooksController", type: :request do
  def app
    Rails.application
  end

  def authenticated_headers(user: nil)
    user ||= create(:user, :librarian)

    session = user.sessions.create!

    {
      "HTTP_AUTHORIZATION" => "Token token=#{session.token}"
    }
  end

  describe "GET /books" do
    it "returns a message when there are no books" do
      get "/books", {}, authenticated_headers

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body)
      expect(body["message"]).to eq("There are no books fitting the search conditions.")
    end

    it "returns paginated books and metadata when there are results" do
      3.times do |i|
        Book.create!(
          title: "Book #{i}",
          author: "Author",
          genre: "Genre",
          isbn: "ISBN-#{i}",
          total_copies: 2
        )
      end

      get "/books", { per_page: 2, page: 1 }, authenticated_headers

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body)

      expect(body["books"].size).to eq(2)
      expect(body["pagination"]["page"]).to eq(1)
      expect(body["pagination"]["per_page"]).to eq(2)
      expect(body["pagination"]["total_count"]).to eq(3)
      expect(body["pagination"]["total_pages"]).to eq(2)
    end

    it "applies text search via q parameter" do
      create(:book)
      create(:book, title: "Domain-Driven Design", author: "Eric Evans", genre: "Programming", isbn: "9780321125217", total_copies: 2)

      get "/books", { q: "clean" }, authenticated_headers

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body)

      expect(body["books"].size).to eq(1)
      expect(body["books"].first["title"]).to eq("Clean Code")
    end
  end

  describe "POST /books" do
    it "creates a book with valid params" do
      params = {
        book: {
          title: "Clean Code",
          author: "Robert C. Martin",
          genre: "Programming",
          isbn: "9780132350884",
          total_copies: 3
        }
      }

      post "/books", params, authenticated_headers

      puts(JSON.parse(last_response.body))
      expect(last_response.status).to eq(201)
      body = JSON.parse(last_response.body)
      expect(body["title"]).to eq("Clean Code")
    end

    it "returns errors with invalid params" do
      post "/books", { book: { title: "" } }, authenticated_headers

      expect(last_response.status).to eq(422)
      body = JSON.parse(last_response.body)
      expect(body["message"]).to include("prevented the book creation")
    end
  end

  describe "GET /books/:id" do
    it "returns the book when found" do
      book = Book.create!(
        title: "Clean Code",
        author: "Robert C. Martin",
        genre: "Programming",
        isbn: "9780132350884",
        total_copies: 3
      )

      get "/books/#{book.id}", {}, authenticated_headers

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body)
      expect(body["id"]).to eq(book.id)
    end

    it "returns not found when book does not exist" do
      get "/books/999999", {}, authenticated_headers

      expect(last_response.status).to eq(404)
      body = JSON.parse(last_response.body)
      expect(body["message"]).to eq("Book not found")
    end
  end
end
