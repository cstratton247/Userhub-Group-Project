class RenameTopicToContentOnPosts < ActiveRecord::Migration[7.1]
  def up
    rename_column :posts, :topic, :content
    change_column :posts, :content, :text
  end

  def down
    change_column :posts, :content, :string
    rename_column :posts, :content, :topic
  end
end
