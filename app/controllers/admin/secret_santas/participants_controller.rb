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

  def destroy
    participant = @secret_santa.participants.find(params[:id])
    participant.destroy
    redirect_after_change "#{participant.name} was removed."
  end
end
