class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :username, null: false, index: { unique: true }
      t.string :name, null: false
      t.string :password_digest
      t.boolean :admin, null: false, default: false

      t.timestamps
    end
  end
end
