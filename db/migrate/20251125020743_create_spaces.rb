class CreateSpaces < ActiveRecord::Migration[8.1]
  def change
    create_table :spaces do |t|
      t.string :name, null: false # TODO: unique index
      t.string :slug, null: false # TODO: unique index
      t.string :join_code
      t.boolean :public, null: false

      t.timestamps
    end
  end
end
