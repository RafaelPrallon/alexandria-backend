class Book < ApplicationRecord
  validates_numericality_of :total_copies, { only_integer: true, greater_than: 0 }
  validates_presence_of :title, :author, :genre, :isbn, :total_copies
  validates_uniqueness_of :isbn
end
