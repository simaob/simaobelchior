# For the admin controllers that change who's in a Secret Santa or who won't draw whom.
# Adding someone or changing who's kept apart undoes the draw, so the message after it
# says to draw again. Removing someone mends the draw instead, see SecretSanta#remove.
module ChangesSecretSanta
  extend ActiveSupport::Concern

  included do
    before_action :set_secret_santa
  end

  private

  def set_secret_santa
    @secret_santa = SecretSanta.find(params[:secret_santa_id])
  end

  def redirect_after_change(notice)
    notice += " Draw the names again." if @secret_santa.clear_draw
    redirect_to admin_secret_santa_path(@secret_santa), notice: notice
  end

  def redirect_with_errors(record)
    redirect_to admin_secret_santa_path(@secret_santa), alert: record.errors.full_messages.to_sentence
  end
end
