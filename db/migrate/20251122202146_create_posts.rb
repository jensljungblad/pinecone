class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.text :message, null: false
      t.boolean :published, default: false, null: false
      t.references :space, null: false, foreign_key: true

      t.timestamps
    end
  end
end
