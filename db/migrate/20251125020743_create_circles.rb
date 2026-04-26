class CreateCircles < ActiveRecord::Migration[8.1]
  def change
    create_table :circles do |t|
      t.string :name, null: false
      t.string :join_code, null: false

      t.timestamps
    end

    add_index :circles, :join_code, unique: true
  end
end
