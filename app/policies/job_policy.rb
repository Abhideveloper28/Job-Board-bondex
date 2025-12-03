class JobPolicy < ApplicationPolicy
  def create?
    user&.employer?
  end

  def update?
    user&.employer? && record.employer_id == user.id
  end

  def destroy?
    update?
  end

  def index?
    true
  end

  def show?
    true
  end
end
