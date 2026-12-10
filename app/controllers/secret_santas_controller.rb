# The page behind a person's Secret Santa link: who they're buying for and how much to
# spend, in their language. See SecretSanta::Participant.
#
# Not counted as a visit (see CountsPageViews), since the address holds the person's token.
# It inherits from ActionController::Base rather than ApplicationController to skip the
# modern-browser check: the links go to family on older phones, and the page is plain HTML and CSS.
class SecretSantasController < ActionController::Base
  layout "secret_santa"

  around_action :use_participants_language
  # The address holds the token, so requests for the page's fonts send no referrer at all
  before_action { response.set_header("Referrer-Policy", "no-referrer") }

  def show
    @secret_santa = participant.secret_santa
    @recipient = participant.recipient
  end

  private

  def participant
    @participant ||= SecretSanta::Participant.find_by!(token: params[:token])
  end

  def use_participants_language(&action)
    I18n.with_locale(participant.locale, &action)
  end
end
