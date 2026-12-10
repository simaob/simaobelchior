# Pairs in a Secret Santa who won't draw each other, like couples
class Admin::SecretSantas::ExclusionsController < ApplicationController
  before_action :require_authentication
  include ChangesSecretSanta

  def create
    pair = params.require(:exclusion)
    exclusion = @secret_santa.exclusions.new(
      participant: @secret_santa.participants.find(pair[:participant_id]),
      other_participant: @secret_santa.participants.find(pair[:other_participant_id])
    )

    if exclusion.save
      redirect_after_change "#{exclusion.names} won't draw each other."
    else
      redirect_with_errors exclusion
    end
  end

  def destroy
    exclusion = @secret_santa.exclusions.find(params[:id])
    exclusion.destroy
    redirect_after_change "#{exclusion.names} can draw each other again."
  end
end
