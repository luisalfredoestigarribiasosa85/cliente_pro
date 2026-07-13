class AddSubscriptionAndApiFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :subscription_plan, :string, null: false, default: "free"
    add_column :users, :subscription_status, :string, null: false, default: "active"
    add_column :users, :subscription_provider, :string
    add_column :users, :subscription_started_at, :datetime
    add_column :users, :subscription_ends_at, :datetime
    add_column :users, :external_subscription_id, :string
    add_column :users, :api_token, :string

    add_index :users, :api_token, unique: true
    add_index :users, :subscription_plan
    add_index :users, :subscription_status
  end
end
