# Adds and removes people in a Secret Santa, and sets the language of their page.
class Admin::SecretSantas::ParticipantsController < ApplicationController
  before_action :require_authentication
  include ChangesSecretSanta

  def create
    participant = @secret_santa.participants.new(params.require(:participant).permit(:name, :locale))

    if participant.save
      redirect_after_change "#{participant.name} was added."
    else
      redirect_with_errors participant
    end
  end

  # Only the language, which doesn't change the draw
  def update
    participant = @secret_santa.participants.find(params[:id])

    if participant.update(params.require(:participant).permit(:locale))
      redirect_to admin_secret_santa_path(@secret_santa), notice: "#{participant.name}'s page is now in #{participant.language}."
    else
      redirect_with_errors participant
    end
  end

  # After the draw, only whoever drew them gets someone new, see SecretSanta#remove
  def destroy
    participant = @secret_santa.participants.find(params[:id])
    changed = @secret_santa.remove(participant)
    redirect_to admin_secret_santa_path(@secret_santa), notice: [ "#{participant.name} was removed.", after_removing(changed) ].compact.join(" ")
  end

  private

  # Names whoever has someone new, so they can be told, without saying who that is
  def after_removing(changed)
    if changed.nil?
      "Draw the names again."
    elsif changed.one?
      "#{changed.first.name} now has someone else to buy for. Ask #{changed.first.name} to open their link again."
    elsif changed.any?
      "#{changed.map(&:name).sort.to_sentence} now have someone else to buy for. Ask them to open their links again."
    end
  end
end
