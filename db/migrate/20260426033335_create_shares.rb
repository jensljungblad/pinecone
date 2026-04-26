class CreateShares < ActiveRecord::Migration[8.1]
  def change
    create_table :shares do |t|
      t.references :circle, null: false, foreign_key: true
      t.references :shareable, polymorphic: true, null: false

      t.timestamps
    end

    add_index :shares,
      [ :circle_id, :shareable_type, :shareable_id ],
      unique: true,
      name: "index_shares_on_circle_and_shareable"
  end
end
