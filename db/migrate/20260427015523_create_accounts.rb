class CreateAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts do |t|
      t.boolean :enable_comments, null: false, default: false
      t.boolean :enable_reactions, null: false, default: false

      t.timestamps
    end
  end
end
