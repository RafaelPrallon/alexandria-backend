class BooksController < ApplicationController
  before_action :set_book, only: %i[show update destroy]
  before_action :authorize_book, only: %i[show update destroy]
  before_action :build_and_authorize_book, only: %i[create]

  def index
    authorize Book
    @books = policy_scope(Book)
    @books = search_books(@books)
    paginated = paginate(@books)

    if paginated[:records].empty?
      render json: { message: "There are no books fitting the search conditions." }, status: :ok
    else
      render json: paginate_response(paginated, key_name: :books), status: :ok
    end
  end

  def show
    if @book
      render json: @book, status: :ok
    else
      render json: { message: "Book not found" }, status: :not_found
    end
  end

  def create
    if @book.save
      render json: @book, status: :created
    else
      render json: { message: "The following issues prevented the book creation: #{@book.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  def update
    unless @book
      render json: { message: "Book not found" }, status: :not_found
    end

    if @book.update(book_params)
      render json: @book.reload, status: :ok
    else
      render json: { message: "The following issues prevented the book update: #{@book.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  def destroy
    unless @book
      render json: { message: "Book not found" }, status: :not_found
    end

    if @book.delete
      render json: { message: "Book successfully deleted" }, status: :ok
    else
      render json: { message: "The following issues prevented the book removal: #{@book.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  private

  def search_params
    params.permit(:author, :title, :genre)
  end

  def search_books(scope)
    # Busca textual genérica (q) em título, autor e gênero, case-insensitive
    if params[:q].present?
      term = "%#{params[:q]}%"
      scope = scope.where(
        "title ILIKE :term OR author ILIKE :term OR genre ILIKE :term",
        term: term
      )
    end

    # Filtros exatos opcionais (author, title, genre)
    search_params.each do |key, value|
      next if value.blank?

      scope = scope.where(key => value)
    end

    scope
  end

  def set_book
    @book = Book.find_by(id: params[:id])
  end

  def authorize_book
    authorize @book if @book
  end

  def build_and_authorize_book
    @book = Book.new(book_params)
    authorize @book
  end

  def book_params
    params.require(:book).permit(:title, :author, :genre, :isbn, :total_copies)
  end
end
