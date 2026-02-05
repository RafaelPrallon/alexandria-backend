class Borrow < ApplicationRecord
  belongs_to :user
  belongs_to :book

  validates_uniqueness_of(:book, scope: :user_id)

  scope :overdue, ->(date = Date.today) { where("due_date < ?", date) }
  alias_attribute :borrowed_at, :created_at
end
