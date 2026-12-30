class CreateSlideshows < ActiveRecord::Migration[8.1]

  def change
    create_table :slideshows do |t|
      t.integer :interval
      t.integer :year
      t.json :photo_ids, null: false, default: []
      t.timestamps
    end
  end

end
