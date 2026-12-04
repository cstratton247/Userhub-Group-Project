class AddUsernameAndRoleToUsers < ActiveRecord::Migration[7.1]
  def up
    add_column :users, :username, :string
    add_column :users, :role, :string, default: "user", null: false

    execute "UPDATE users SET username = 'user_' || id"

    change_column_null :users, :username, false

    add_index :users, :username, unique: true
    add_index :users, :email, unique: true
  end

  def down
    remove_index :users, :email
    remove_column :users, :username
    remove_column :users, :role
  end
end