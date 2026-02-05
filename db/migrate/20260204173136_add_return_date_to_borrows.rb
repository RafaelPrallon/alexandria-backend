class AddReturnDateToBorrows < ActiveRecord::Migration[8.1]
  def change
    add_column :borrows, :return_date, :date
  end
end
