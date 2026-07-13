class CreateOrganizationsAndMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :slug, null: false

      t.timestamps
    end

    add_index :organizations, :slug, unique: true

    create_table :memberships do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.references :organization, null: false, foreign_key: true
      t.integer :role, null: false, default: 0

      t.timestamps
    end

    add_reference :customers, :organization, foreign_key: true
    add_reference :reminders, :organization, foreign_key: true
    add_reference :message_templates, :organization, foreign_key: true

    reversible do |dir|
      dir.up do
        User.reset_column_information
        Customer.reset_column_information
        Reminder.reset_column_information
        MessageTemplate.reset_column_information

        User.find_each do |user|
          organization_name = user.business_name.presence || user.email.split("@").first
          organization = Organization.create!(
            name: organization_name,
            slug: "#{organization_name.parameterize.presence || 'organization'}-#{user.id}"
          )

          Membership.create!(user: user, organization: organization, role: :owner)

          Customer.where(user_id: user.id).update_all(organization_id: organization.id)
          Reminder.where(user_id: user.id).update_all(organization_id: organization.id)
          MessageTemplate.where(user_id: user.id).update_all(organization_id: organization.id)
        end
      end
    end

    change_column_null :customers, :organization_id, false
    change_column_null :reminders, :organization_id, false
    change_column_null :message_templates, :organization_id, false
  end
end
