# Secret Santas for family and friends: who's in each one, who won't draw whom, the draw,
# and each person's link. See SecretSanta.
class Admin::SecretSantasController < ApplicationController
  before_action :require_authentication
  before_action :set_secret_santa, only: %i[show edit update destroy draw]

  def index
    @secret_santas = SecretSanta.order(created_at: :desc).includes(:participants)
  end

  def show
  end

  def new
    @secret_santa = SecretSanta.new
  end

  def create
    @secret_santa = SecretSanta.new(secret_santa_params(:people, :people_locale))

    if @secret_santa.save
      redirect_to admin_secret_santa_path(@secret_santa), notice: "#{@secret_santa.name} is ready. Draw the names when everyone's in."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @secret_santa.update(secret_santa_params)
      redirect_to admin_secret_santa_path(@secret_santa), notice: "#{@secret_santa.name} was updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @secret_santa.destroy
    redirect_to admin_secret_santas_path, notice: "#{@secret_santa.name} was deleted."
  end

  def draw
    if @secret_santa.draw
      redirect_to admin_secret_santa_path(@secret_santa), notice: "The names are drawn. Each person's link now shows who they got."
    else
      redirect_to admin_secret_santa_path(@secret_santa), alert: @secret_santa.errors.full_messages.to_sentence
    end
  end

  private

  def set_secret_santa
    @secret_santa = SecretSanta.find(params[:id])
  end

  # The people are only listed when making a new one. After that they're added one at a time.
  def secret_santa_params(*new_only)
    params.require(:secret_santa).permit(:name, :budget, *new_only)
  end
end
