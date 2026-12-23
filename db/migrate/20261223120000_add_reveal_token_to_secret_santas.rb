class AddRevealTokenToSecretSantas < ActiveRecord::Migration[8.1]
  def up
    add_column :secret_santas, :reveal_token, :string

    # The Secret Santas already set up need a link too
    select_values("SELECT id FROM secret_santas").each do |id|
      execute "UPDATE secret_santas SET reveal_token = #{quote(SecureRandom.base58(24))} WHERE id = #{id.to_i}"
    end

    change_column_null :secret_santas, :reveal_token, false
    add_index :secret_santas, :reveal_token, unique: true
  end

  def down
    remove_column :secret_santas, :reveal_token
  end
end
