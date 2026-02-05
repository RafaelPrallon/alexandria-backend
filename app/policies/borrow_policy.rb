class BorrowPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user&.admin? || user&.librarian?
        scope.all
      elsif user
        scope.where(user_id: user.id)
      else
        scope.none
      end
    end
  end

  def index?
    !user.nil?
  end

  def show?
    staff? || owns_record?
  end

  def create?
    staff?
  end

  def update?
    staff? || owns_record?
  end

  def destroy?
    staff? || owns_record?
  end

  def return?
    staff?
  end

  private

  def owns_record?
    user && record.respond_to?(:user_id) && record.user_id == user.id
  end
end
