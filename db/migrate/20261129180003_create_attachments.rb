class CreateAttachments < ActiveRecord::Migration[7.1]
  def change
    create_table :attachments do |t|
      t.references :post, null: false, foreign_key: true
      t.string :file_name, null: false
      t.string :file_type, null: false
      t.integer :file_size, null: false

      t.timestamps
    end
  end
end
