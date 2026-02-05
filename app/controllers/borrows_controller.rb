class BorrowsController < ApplicationController
  before_action :set_borrow, only: %i[show update return destroy]
  before_action :authorize_borrow, only: %i[show update return destroy]
  before_action :build_and_authorize_borrow, only: %i[create]

  def index
    authorize Borrow
    @borrows = policy_scope(Borrow)
    @borrows = @borrows.where(search_params) if search_params.values.any?(&:present?)
    paginated = paginate(@borrows)

    if paginated[:records].empty?
      render json: { message: "There are no borrows fitting the search conditions." }, status: :ok
    else
      render json: paginate_response(paginated, key_name: :borrows), status: :ok
    end
  end

  def show
    if @borrow
      render json: @borrow, status: :ok
    else
      render json: { message: "Borrow not found" }, status: :not_found
    end
  end

  def create
    @borrow.due_date = Date.today + 2.weeks
    if @borrow.save
      render json: @borrow, status: :created
    else
      render json: { message: "The following issues prevented the borrow creation: #{@borrow.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  def update
    unless @borrow
      render json: { message: "Borrow not found" }, status: :not_found
    end

    if @borrow.update(borrow_params)
      render json: @borrow.reload, status: :ok
    else
      render json: { message: "The following issues prevented the borrow update: #{@borrow.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  def return
    if @borrow
      @borrow.return_date = Date.today
      if @borrow.save
        render json: @borrow.reload, status: :ok
      else
        render json: { message: "The following issues prevented the books return: #{@borrow.errors.full_messages}" }, status: :unprocessable_entity
      end
    else
      render json: { message: "Borrow not found" }, status: :not_found
    end
  end

  def destroy
    unless @borrow
      render json: { message: "Borrow not found" }, status: :not_found
      return
    end

    if @borrow.destroy
      render json: { message: "Borrow successfully deleted" }, status: :ok
    else
      render json: { message: "The following issues prevented the borrow removal: #{@borrow.errors.full_messages}" }, status: :unprocessable_entity
    end
  end

  private

  def set_borrow
    @borrow = Borrow.find_by(id: params[:id])
  end

  def authorize_borrow
    authorize @borrow if @borrow
  end

  def build_and_authorize_borrow
    @borrow = Borrow.new(borrow_params)
    authorize @borrow
  end

  def search_params
    params.permit(:user_id, :book_id)
  end

  def borrow_params
    params.require(:borrow).permit(:user_id, :book_id)
  end
end
