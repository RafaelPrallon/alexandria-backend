class UserPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      # Admin vê todos; librarian vê todos exceto admins; membro vê apenas a si mesmo.
      if user&.admin?
        scope.all
      elsif user&.librarian?
        scope.where.not(user_type: :admin)
      elsif user
        scope.where(id: user.id)
      else
        scope.none
      end
    end
  end

  def index?
    staff?
  end

  def show?
    staff? || owns_record?
  end

  def create?
    admin?
  end

  def update?
    # Admin pode atualizar qualquer um; usuário pode atualizar o próprio.
    admin? || owns_record?
  end

  def destroy?
    # Apenas admin, e impedimos que o usuário delete a si mesmo por segurança básica.
    admin? && !owns_record?
  end

  private

  def owns_record?
    user && record.is_a?(User) && record.id == user.id
  end
end
