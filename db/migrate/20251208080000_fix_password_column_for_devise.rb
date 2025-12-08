class FixPasswordColumnForDevise < ActiveRecord::Migration[8.1]
  def change
    # Remove the old password column
    remove_column :users, :password, :string if column_exists?(:users, :password)
    
    # Add Devise's required encrypted_password column
    add_column :users, :encrypted_password, :string, null: false, default: "" unless column_exists?(:users, :encrypted_password)
  end
end

