# Guides a family through opening their Secret Santa presents together, on one phone or a TV:
# they pick one of three ways to do it, then follow it turn by turn. See SecretSanta::Reveal.
#
# The link has a token of its own, and anyone with it can see who had whom. Each turn is a page
# with only that turn's names, hidden until tapped, so nothing shows early and refreshing is safe.
#
# Like SecretSantasController, it isn't counted as a visit and it lets in older phones.
class SecretSantaRevealsController < ActionController::Base
  layout "secret_santa"

  before_action :set_secret_santa
  around_action :use_language
  # The address holds the token, so requests for the page's fonts send no referrer at all
  before_action { response.set_header("Referrer-Policy", "no-referrer") }
  before_action :require_draw, except: :show

  # Pick a way to do it
  def show
  end

  # How that way works, and who goes first
  def way
    @way = params[:way]
  end

  def turn
    @way = params[:way]
    turns = SecretSanta::Reveal.new(@secret_santa, @way, first: params[:first]).turns
    @step = params[:step].to_i
    @total = turns.size
    @turn = turns[@step - 1] if @step.positive?
    return redirect_to(secret_santa_reveal_done_path) unless @turn

    @next_turn = turns[@step]
  end

  # Everyone, and who they had
  def done
    @givers = @secret_santa.participants.includes(:recipient)
  end

  private

  def set_secret_santa
    @secret_santa = SecretSanta.find_by!(reveal_token: params[:token])
  end

  def require_draw
    redirect_to secret_santa_reveal_path unless @secret_santa.drawn?
  end

  # Everyone shares the page, so it starts in the language most of them have
  def use_language(&action)
    language = picked_language || @secret_santa.participants.map(&:locale).tally.max_by(&:last)&.first
    I18n.with_locale(language || I18n.default_locale, &action)
  end

  def picked_language
    params[:lang] if SecretSanta::Participant::LANGUAGES.key?(params[:lang])
  end

  # Keeps the language they picked from page to page
  def default_url_options
    { lang: picked_language }.compact
  end
end
