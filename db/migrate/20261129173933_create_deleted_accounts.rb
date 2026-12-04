class CreateDeletedAccounts < ActiveRecord::Migration[7.1]
  def change
    create_table :deleted_accounts do |t|
      t.timestamps
    end
  end
end