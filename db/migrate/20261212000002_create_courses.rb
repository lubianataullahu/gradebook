class CreateCourses < ActiveRecord::Migration[8.0]
  def change
    create_table :courses do |t|
      t.string :code,     null: false
      t.string :name,     null: false
      t.string :semester, null: false
      t.text   :catalog_data
      t.timestamps
    end
    add_index :courses, :code, unique: true
  end
end
