class CreateAttachments < ActiveRecord::Migration[8.1]
  def change
    create_table :attachments do |t|
      t.references :post, null: false, foreign_key: true
      t.integer :position # TODO: set null false

      t.timestamps
    end
  end
end
